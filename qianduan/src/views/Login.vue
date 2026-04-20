<template>
  <div class="login-wrapper">
    <el-card class="login-card">
      <div class="login-header">
        <img src="@/assets/logo.png" alt="logo" class="logo" />
        <h2>用户实名鉴权登录</h2>
        <p>请输入您的有效身份证件以查看挂号信息</p>
      </div>
      <el-form :model="loginForm" :rules="rules" ref="loginFormRef">
        <el-form-item prop="idCard">
          <el-input 
            v-model="loginForm.idCard" 
            placeholder="请输入18位身份证号码"
            prefix-icon="User"
            maxlength="18"
            clearable
          />
        </el-form-item>
        <el-form-item prop="password">
          <el-input 
            v-model="loginForm.password" 
            placeholder="请输入密码（身份证后 6 位）"
            prefix-icon="Lock"
            type="password"
            show-password
            maxlength="6"
            clearable
          />
        </el-form-item>
        <el-form-item>
          <el-button type="primary" class="login-btn" @click="handleLogin" :loading="loading">
            登录系统
          </el-button>
        </el-form-item>
        <div class="back-link">
          <el-link type="info" @click="$router.push('/chat')">返回智能客服</el-link>
        </div>
      </el-form>
    </el-card>
  </div>
</template>

<script setup>
import { reactive, ref } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { User, Lock } from '@element-plus/icons-vue'
import axios from 'axios'

const router = useRouter()
const loginFormRef = ref(null)
const loading = ref(false)

const loginForm = reactive({
  idCard: '',
  password: ''
})

const rules = {
  idCard: [
    { required: true, message: '请输入身份证号码', trigger: 'blur' },
    { len: 18, message: '身份证号码长度必须为18位', trigger: 'blur' }
  ],
  password: [
    { required: true, message: '请输入密码', trigger: 'blur' },
    { len: 6, message: '密码长度必须为6位', trigger: 'blur' }
  ]
}

const handleLogin = () => {
  loginFormRef.value.validate(async (valid) => {
    if (valid) {
      if (loginForm.password !== loginForm.idCard.slice(-6)) {
        ElMessage.error('密码不正确，请确保为身份证后六位')
        return
      }
      loading.value = true
      try {
        const res = await axios.post('/api/appointment/login', {
          idCard: loginForm.idCard,
          password: loginForm.password
        })
        if (res.data.success) {
          ElMessage.success('登录成功')
          localStorage.setItem('user_token', res.data.token)
          localStorage.setItem('user_idCard', res.data.idCard)
          router.push('/profile')
        } else {
          ElMessage.error(res.data.message || '登录失败')
        }
      } catch (err) {
        ElMessage.error('网络请求失败')
      } finally {
        loading.value = false
      }
    }
  })
}
</script>

<style scoped>
.login-wrapper {
  display: flex;
  justify-content: center;
  align-items: center;
  height: 100vh;
  background: linear-gradient(135deg, #f5f7fa 0%, #c3cfe2 100%);
}

.login-card {
  width: 420px;
  border-radius: 12px;
  box-shadow: 0 8px 20px rgba(0,0,0,0.08);
  padding: 20px;
}

.login-header {
  text-align: center;
  margin-bottom: 30px;
}

.logo {
  width: 80px;
  height: 80px;
  margin-bottom: 10px;
}

.login-header h2 {
  margin: 0;
  font-size: 22px;
  color: #333;
}

.login-header p {
  font-size: 14px;
  color: #909399;
  margin-top: 8px;
}

.login-btn {
  width: 100%;
  font-size: 16px;
  border-radius: 8px;
  padding: 12px 0;
}

.back-link {
  text-align: center;
  margin-top: 15px;
}
</style>
