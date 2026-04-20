<template>
  <div class="profile-layout">
    <div class="sidebar">
      <div class="user-info">
        <el-avatar :size="60" style="background-color: #409eff;">UID</el-avatar>
        <div class="user-meta">
          <h3>我的就诊</h3>
          <p>ID: {{ hiddenIdCard }}</p>
        </div>
      </div>
      <el-menu default-active="1" class="profile-menu">
        <el-menu-item index="1">
          <el-icon><Calendar /></el-icon>
          <span>挂号记录</span>
        </el-menu-item>
        <el-menu-item index="2" @click="$router.push('/chat')">
          <el-icon><ChatDotRound /></el-icon>
          <span>返回客服</span>
        </el-menu-item>
        <el-menu-item index="3" @click="handleLogout" style="color: #f56c6c;">
          <el-icon><SwitchButton /></el-icon>
          <span>退出登录</span>
        </el-menu-item>
      </el-menu>
    </div>
    
    <div class="main-content">
      <div class="header-section">
        <h2>挂号详情管理</h2>
        <el-button type="primary" @click="fetchData" circle icon="Refresh" />
      </div>

      <div class="cards-container" v-loading="loading">
        <template v-if="appointments && appointments.length > 0">
          <el-card v-for="item in appointments" :key="item.id" class="appointment-card" shadow="hover">
            <div class="card-header">
              <span class="dept-badge">{{ item.department }}</span>
              <span class="date-text">{{ item.date }} {{ item.time }}</span>
            </div>
            <div class="card-body">
              <div class="info-row">
                <span class="label">就诊人：</span>
                <span class="value">{{ item.username }} ({{ item.gender || '-' }} / {{ item.age || '-' }}岁)</span>
              </div>
              <div class="info-row">
                <span class="label">主治医生：</span>
                <span class="value doc-name">{{ item.doctorName || '待分配' }}</span>
              </div>
              <div class="info-row">
                <span class="label">身份证号：</span>
                <span class="value">{{ maskIdCard(item.idCard) }}</span>
              </div>
            </div>
            <div class="card-footer">
              <el-tag type="success" effect="dark" size="small">预约成功</el-tag>
            </div>
          </el-card>
        </template>
        <el-empty v-else description="暂无挂号记录，去智能客服让晓洋帮您预约吧！" />
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import axios from 'axios'
import { Calendar, ChatDotRound, SwitchButton, Refresh } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'

const router = useRouter()
const idCard = ref(localStorage.getItem('user_idCard') || '')
const appointments = ref([])
const loading = ref(false)

const hiddenIdCard = computed(() => maskIdCard(idCard.value))

const maskIdCard = (id) => {
  if (!id || id.length < 18) return id
  return id.replace(/^(.{6})(.*)(.{4})$/, '$1********$3')
}

const handleLogout = () => {
  localStorage.removeItem('user_token')
  localStorage.removeItem('user_idCard')
  router.push('/login')
}

const fetchData = async () => {
  if (!idCard.value) return;
  loading.value = true
  try {
    const res = await axios.get('/api/appointment/list', {
      params: { idCard: idCard.value }
    })
    if (res.data.success) {
      appointments.value = res.data.data || []
    } else {
      ElMessage.error(res.data.message || '获取数据失败')
    }
  } catch (err) {
    ElMessage.error('网络请求失败')
  } finally {
    loading.value = false
  }
}

onMounted(() => {
  fetchData()
})
</script>

<style scoped>
.profile-layout {
  display: flex;
  height: 100vh;
  background-color: #f0f2f5;
}

.sidebar {
  width: 260px;
  background-color: #fff;
  box-shadow: 2px 0 8px rgba(0,0,0,0.05);
  display: flex;
  flex-direction: column;
}

.user-info {
  padding: 40px 20px 20px;
  text-align: center;
  border-bottom: 1px solid #f0f0f0;
}

.user-meta h3 {
  margin: 15px 0 5px;
  color: #333;
}

.user-meta p {
  margin: 0;
  font-size: 13px;
  color: #999;
}

.profile-menu {
  border-right: none;
  flex: 1;
  padding-top: 20px;
}

.main-content {
  flex: 1;
  padding: 30px 40px;
  overflow-y: auto;
}

.header-section {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 30px;
}

.header-section h2 {
  margin: 0;
  color: #1f2f3d;
  font-size: 24px;
}

.cards-container {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(340px, 1fr));
  gap: 20px;
}

.appointment-card {
  border-radius: 12px;
  transition: all 0.3s;
  cursor: default;
  border: none;
}

.appointment-card:hover {
  transform: translateY(-5px);
  box-shadow: 0 12px 24px rgba(0,0,0,0.1) !important;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 15px;
  padding-bottom: 15px;
  border-bottom: 1px dashed #ebeef5;
}

.dept-badge {
  background-color: #ecf5ff;
  color: #409eff;
  padding: 4px 12px;
  border-radius: 15px;
  font-weight: bold;
  font-size: 14px;
}

.date-text {
  display: flex;
  align-items: center;
  color: #909399;
  font-size: 13px;
  gap: 5px;
}

.card-body {
  margin-bottom: 15px;
}

.info-row {
  margin-bottom: 10px;
  display: flex;
  align-items: center;
}

.info-row .label {
  color: #909399;
  width: 80px;
  font-size: 14px;
}

.info-row .value {
  color: #303133;
  font-size: 14px;
  font-weight: 500;
}

.doc-name {
  color: #e6a23c !important;
}

.card-footer {
  display: flex;
  justify-content: flex-end;
}
</style>
