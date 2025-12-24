<template>
  <div class="app-container">
    <header class="header">
      <h1>🚀 量化交易展示平台</h1>
      <div class="header-stats">
        <div class="stat-item">
          <span class="stat-label">总收益率</span>
          <span class="stat-value positive">+{{ portfolio.totalReturn }}%</span>
        </div>
        <div class="stat-item">
          <span class="stat-label">策略数量</span>
          <span class="stat-value">{{ strategies.length }}</span>
        </div>
        <div class="stat-item">
          <span class="stat-label">今日盈亏</span>
          <span class="stat-value" :class="portfolio.todayPnl >= 0 ? 'positive' : 'negative'">
            {{ portfolio.todayPnl >= 0 ? '+' : '' }}{{ portfolio.todayPnl }}%
          </span>
        </div>
      </div>
    </header>

    <div class="main-content">
      <!-- 左侧面板 - 策略列表 -->
      <aside class="sidebar">
        <div class="panel">
          <h2>策略列表</h2>
          <div class="strategy-list">
            <div 
              v-for="strategy in strategies" 
              :key="strategy.id"
              class="strategy-item"
              :class="{ active: selectedStrategy?.id === strategy.id }"
              @click="selectStrategy(strategy)"
            >
              <div class="strategy-header">
                <span class="strategy-name">{{ strategy.name }}</span>
                <span class="status-badge" :class="strategy.status">
                  {{ strategy.status === 'running' ? '运行中' : '已停止' }}
                </span>
              </div>
              <div class="strategy-stats">
                <div class="mini-stat">
                  <span>收益:</span>
                  <span :class="strategy.return >= 0 ? 'positive' : 'negative'">
                    {{ strategy.return >= 0 ? '+' : '' }}{{ strategy.return }}%
                  </span>
                </div>
                <div class="mini-stat">
                  <span>胜率:</span>
                  <span>{{ strategy.winRate }}%</span>
                </div>
              </div>
            </div>
          </div>
        </div>

        <!-- 市场行情 -->
        <div class="panel market-info">
          <h2>市场行情</h2>
          <div class="market-list">
            <div v-for="market in markets" :key="market.symbol" class="market-item">
              <div class="market-symbol">{{ market.symbol }}</div>
              <div class="market-price">¥{{ market.price }}</div>
              <div class="market-change" :class="market.change >= 0 ? 'positive' : 'negative'">
                {{ market.change >= 0 ? '+' : '' }}{{ market.change }}%
              </div>
            </div>
          </div>
        </div>
      </aside>

      <!-- 中间面板 - 图表展示 -->
      <main class="main-panel">
        <div class="panel">
          <h2>收益曲线</h2>
          <LineChart :chartData="profitChartData" />
        </div>

        <div class="panel">
          <h2>交易记录</h2>
          <div class="trade-list">
            <table>
              <thead>
                <tr>
                  <th>时间</th>
                  <th>代码</th>
                  <th>方向</th>
                  <th>价格</th>
                  <th>数量</th>
                  <th>盈亏</th>
                </tr>
              </thead>
              <tbody>
                <tr v-for="trade in recentTrades" :key="trade.id">
                  <td>{{ trade.time }}</td>
                  <td>{{ trade.symbol }}</td>
                  <td>
                    <span class="trade-direction" :class="trade.direction">
                      {{ trade.direction === 'buy' ? '买入' : '卖出' }}
                    </span>
                  </td>
                  <td>¥{{ trade.price }}</td>
                  <td>{{ trade.volume }}</td>
                  <td :class="trade.pnl >= 0 ? 'positive' : 'negative'">
                    {{ trade.pnl >= 0 ? '+' : '' }}¥{{ trade.pnl }}
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
        </div>
      </main>

      <!-- 右侧面板 - 统计分析 -->
      <aside class="right-panel">
        <div class="panel">
          <h2>策略详情</h2>
          <div v-if="selectedStrategy" class="strategy-detail">
            <div class="detail-item">
              <label>策略名称:</label>
              <span>{{ selectedStrategy.name }}</span>
            </div>
            <div class="detail-item">
              <label>累计收益:</label>
              <span :class="selectedStrategy.return >= 0 ? 'positive' : 'negative'">
                {{ selectedStrategy.return >= 0 ? '+' : '' }}{{ selectedStrategy.return }}%
              </span>
            </div>
            <div class="detail-item">
              <label>胜率:</label>
              <span>{{ selectedStrategy.winRate }}%</span>
            </div>
            <div class="detail-item">
              <label>夏普比率:</label>
              <span>{{ selectedStrategy.sharpe }}</span>
            </div>
            <div class="detail-item">
              <label>最大回撤:</label>
              <span class="negative">{{ selectedStrategy.maxDrawdown }}%</span>
            </div>
            <div class="detail-item">
              <label>交易次数:</label>
              <span>{{ selectedStrategy.tradeCount }}</span>
            </div>
          </div>
          <div v-else class="no-selection">
            请选择一个策略查看详情
          </div>
        </div>

        <div class="panel">
          <h2>持仓分布</h2>
          <DoughnutChart :chartData="positionChartData" />
        </div>

        <div class="panel">
          <h2>风险指标</h2>
          <div class="risk-indicators">
            <div class="indicator-item">
              <div class="indicator-label">波动率</div>
              <div class="indicator-value">12.3%</div>
              <div class="indicator-bar">
                <div class="indicator-fill" style="width: 62%"></div>
              </div>
            </div>
            <div class="indicator-item">
              <div class="indicator-label">贝塔系数</div>
              <div class="indicator-value">0.85</div>
              <div class="indicator-bar">
                <div class="indicator-fill" style="width: 85%"></div>
              </div>
            </div>
            <div class="indicator-item">
              <div class="indicator-label">VaR (95%)</div>
              <div class="indicator-value">-2.1%</div>
              <div class="indicator-bar">
                <div class="indicator-fill negative" style="width: 21%"></div>
              </div>
            </div>
          </div>
        </div>
      </aside>
    </div>
  </div>
</template>

<script>
import { ref, computed } from 'vue'
import LineChart from './components/LineChart.vue'
import DoughnutChart from './components/DoughnutChart.vue'

export default {
  name: 'App',
  components: {
    LineChart,
    DoughnutChart
  },
  setup() {
    // 组合数据
    const portfolio = ref({
      totalReturn: 28.5,
      todayPnl: 1.2,
      totalValue: 1285000
    })

    // 策略列表
    const strategies = ref([
      { id: 1, name: '趋势跟踪策略', status: 'running', return: 35.2, winRate: 68, sharpe: 1.85, maxDrawdown: -12.3, tradeCount: 128 },
      { id: 2, name: '均值回归策略', status: 'running', return: 22.8, winRate: 72, sharpe: 1.62, maxDrawdown: -8.5, tradeCount: 95 },
      { id: 3, name: '网格交易策略', status: 'running', return: 18.5, winRate: 65, sharpe: 1.45, maxDrawdown: -10.2, tradeCount: 256 },
      { id: 4, name: '套利策略', status: 'stopped', return: 12.3, winRate: 58, sharpe: 1.28, maxDrawdown: -6.8, tradeCount: 42 },
      { id: 5, name: '动量策略', status: 'running', return: 31.7, winRate: 70, sharpe: 1.92, maxDrawdown: -15.6, tradeCount: 167 }
    ])

    // 市场行情
    const markets = ref([
      { symbol: 'BTC/USDT', price: '42,350.00', change: 2.35 },
      { symbol: 'ETH/USDT', price: '2,248.50', change: -1.28 },
      { symbol: 'BNB/USDT', price: '315.80', change: 0.85 },
      { symbol: 'SOL/USDT', price: '98.45', change: 3.42 }
    ])

    // 交易记录
    const recentTrades = ref([
      { id: 1, time: '14:32:15', symbol: 'BTC', direction: 'buy', price: '42,100', volume: 0.5, pnl: 125 },
      { id: 2, time: '14:28:42', symbol: 'ETH', direction: 'sell', price: '2,250', volume: 5, pnl: -50 },
      { id: 3, time: '14:15:30', symbol: 'BNB', direction: 'buy', price: '314', volume: 10, pnl: 18 },
      { id: 4, time: '14:05:18', symbol: 'SOL', direction: 'buy', price: '97', volume: 20, pnl: 290 },
      { id: 5, time: '13:58:22', symbol: 'BTC', direction: 'sell', price: '41,800', volume: 0.3, pnl: -90 }
    ])

    // 选中的策略
    const selectedStrategy = ref(strategies.value[0])

    const selectStrategy = (strategy) => {
      selectedStrategy.value = strategy
    }

    // 收益曲线数据
    const profitChartData = computed(() => ({
      labels: ['1月', '2月', '3月', '4月', '5月', '6月', '7月', '8月', '9月', '10月', '11月', '12月'],
      datasets: [
        {
          label: '累计收益率',
          data: [0, 2.5, 5.8, 8.2, 12.5, 15.3, 18.7, 21.2, 24.5, 26.8, 28.1, 28.5],
          borderColor: '#10b981',
          backgroundColor: 'rgba(16, 185, 129, 0.1)',
          tension: 0.4,
          fill: true
        }
      ]
    }))

    // 持仓分布数据
    const positionChartData = computed(() => ({
      labels: ['BTC', 'ETH', 'BNB', 'SOL', '现金'],
      datasets: [
        {
          data: [35, 25, 15, 10, 15],
          backgroundColor: [
            '#f59e0b',
            '#8b5cf6',
            '#f97316',
            '#06b6d4',
            '#6b7280'
          ]
        }
      ]
    }))

    return {
      portfolio,
      strategies,
      markets,
      recentTrades,
      selectedStrategy,
      selectStrategy,
      profitChartData,
      positionChartData
    }
  }
}
</script>
