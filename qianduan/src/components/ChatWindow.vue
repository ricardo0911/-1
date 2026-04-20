<template>
  <div class="app-layout">
    <div class="sidebar">
      <div class="logo-section">
        <img src="@/assets/logo.png" alt="硅谷小智" width="160" height="160" />
        <span class="logo-text">晓洋医疗客服</span>
      </div>
      <el-button class="new-chat-button" @click="newChat">
        <i class="fa-solid fa-plus"></i>
        &nbsp;新会话
      </el-button>
      <el-button class="new-chat-button" type="success" @click="showAppointmentDialog = true" style="margin-top: 10px;">
        <i class="fa-solid fa-calendar-check"></i>
        &nbsp;预约挂号
      </el-button>
      <el-button class="new-chat-button" type="primary" @click="$router.push('/login')" style="margin-top: 10px;" plain>
        <i class="fa-solid fa-user-injured"></i>
        &nbsp;我的挂号
      </el-button>
    </div>
    <div class="main-content">
      <div class="chat-container">
        <div class="message-list" ref="messaggListRef">
          <div
            v-for="(message, index) in messages"
            :key="index"
            :class="


              message.isUser ? 'message user-message' : 'message bot-message'
            "
          >
            <!-- 会话图标 -->
            <i
              :class="
                message.isUser
                  ? 'fa-solid fa-user message-icon'
                  : 'fa-solid fa-robot message-icon'
              "
            ></i>
            <!-- 会话内容 -->
            <span>
              <div v-if="message.images && message.images.length">
                <div
                  v-for="(img, imgIndex) in message.images"
                  :key="imgIndex"
                  class="message-image"
                >
                  <img
                    :src="img"
                    @error="imageError"
                    alt="上传的图片"
                    class="uploaded-image"
                  />
                  <div class="image-actions">
                    <el-button
                      size="small"
                      type="primary"
                      @click="analyzeImage(img)"
                      :loading="isAnalyzing"
                    >
                      分析图片
                    </el-button>
                  </div>
                </div>
              </div>
              <span v-html="message.content"></span>
              <!-- loading -->
              <span
                class="loading-dots"
                v-if="message.isThinking || message.isTyping"
              >
                <span class="dot"></span>
                <span class="dot"></span>
              </span>
            </span>
          </div>
        </div>
        <div class="input-container">
          <el-input
            v-model="inputMessage"
            placeholder="请输入消息，或上传图片进行分析"
            @keyup.enter="sendMessage"
          ></el-input>
          <el-upload
            class="image-upload"
            :http-request="customUpload"
            :show-file-list="false"
            accept="image/*"
          >
            <el-button
              :type="isUploading ? 'warning' : 'default'"
              :class="{ 'uploading-btn': isUploading }"
              :title="isUploading ? '正在上传' : '上传图片'"
            >
              <i :class="isUploading ? 'fa-solid fa-spinner fa-spin' : 'fa-solid fa-image'"></i>
            </el-button>
          </el-upload>
          <el-button
            @click="toggleVoiceInput"
            :type="isRecording ? 'danger' : 'default'"
            :class="{ 'recording-btn': isRecording }"
            :title="isRecording ? '点击停止录音' : '点击开始语音输入'"
          >
            <i :class="isRecording ? 'fa-solid fa-stop' : 'fa-solid fa-microphone'"></i>
          </el-button>
          <el-button @click="sendMessage" :disabled="isSending" type="primary"
            >发送</el-button
          >
        </div>
      </div>
    </div>
    <!-- 预约挂号弹窗 -->
    <el-dialog v-model="showAppointmentDialog" title="预约挂号" width="500px">
      <el-form :model="appointmentForm" label-width="100px">
        <el-form-item label="姓名">
          <el-input v-model="appointmentForm.name" placeholder="请输入姓名"></el-input>
        </el-form-item>
        <el-form-item label="身份证号">
          <el-input 
            v-model="appointmentForm.idCard" 
            placeholder="请输入18位身份证号码"
            maxlength="18"
            show-word-limit
          ></el-input>
        </el-form-item>
        <el-form-item label="性别">
          <el-select v-model="appointmentForm.gender" placeholder="输入身份证后自动生成" style="width: 100%" disabled>
            <el-option label="男" value="男"></el-option>
            <el-option label="女" value="女"></el-option>
          </el-select>
        </el-form-item>
        <el-form-item label="年龄">
          <el-select v-model="appointmentForm.age" placeholder="输入身份证后自动生成" style="width: 100%" disabled>
            <el-option v-for="i in 120" :key="i" :label="i + ' 岁'" :value="i"></el-option>
          </el-select>
        </el-form-item>
        <el-form-item label="预约科室">
          <el-select v-model="appointmentForm.department" placeholder="请选择就诊科室" style="width: 100%">
            <el-option label="内科学系" value="内科学系"></el-option>
            <el-option label="口腔科" value="口腔科"></el-option>
            <el-option label="呼吸与危重症医学科" value="呼吸与危重症医学科"></el-option>
            <el-option label="心内科" value="心内科"></el-option>
            <el-option label="感染内科" value="感染内科"></el-option>
            <el-option label="普通内科" value="普通内科"></el-option>
            <el-option label="消化内科" value="消化内科"></el-option>
            <el-option label="神经内科" value="神经内科"></el-option>
            <el-option label="老年医学科" value="老年医学科"></el-option>
            <el-option label="肾内科" value="肾内科"></el-option>
            <el-option label="肿瘤内科" value="肿瘤内科"></el-option>
            <el-option label="重症医学科（内科ICUMICU）" value="重症医学科（内科ICUMICU）"></el-option>
            <el-option label="风湿免疫科" value="风湿免疫科"></el-option>
          </el-select>
        </el-form-item>
        <el-form-item label="预约日期">
          <el-date-picker
            v-model="appointmentForm.date"
            type="date"
            placeholder="请选择就诊日期"
            :disabled-date="disabledDate"
            value-format="YYYY-MM-DD"
            style="width: 100%"
          ></el-date-picker>
        </el-form-item>
        <el-form-item label="时间段">
          <el-select v-model="appointmentForm.timeSlot" placeholder="请选择时间段" style="width: 100%">
            <el-option label="08:00 - 09:00" value="08:00-09:00"></el-option>
            <el-option label="09:00 - 10:00" value="09:00-10:00"></el-option>
            <el-option label="10:00 - 11:00" value="10:00-11:00"></el-option>
            <el-option label="11:00 - 12:00" value="11:00-12:00"></el-option>
            <el-option label="12:00 - 13:00" value="12:00-13:00"></el-option>
            <el-option label="13:00 - 14:00" value="13:00-14:00"></el-option>
            <el-option label="14:00 - 15:00" value="14:00-15:00"></el-option>
            <el-option label="15:00 - 16:00" value="15:00-16:00"></el-option>
            <el-option label="16:00 - 17:00" value="16:00-17:00"></el-option>
            <el-option label="17:00 - 18:00" value="17:00-18:00"></el-option>
          </el-select>
        </el-form-item>
      </el-form>
      <template #footer>
        <span class="dialog-footer">
          <el-button @click="showAppointmentDialog = false">取消</el-button>
          <el-button type="primary" @click="submitAppointment">提交预约</el-button>
        </span>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { onMounted, onUnmounted, ref, watch, reactive } from 'vue'
import axios from 'axios'
import { v4 as uuidv4 } from 'uuid'
import { ElMessage, ElMessageBox } from 'element-plus'

const messaggListRef = ref()
const isSending = ref(false)
const isRecording = ref(false)
let recognition = null
const uuid = ref()
const inputMessage = ref('')
const messages = ref([])
const isUploading = ref(false)
const isAnalyzing = ref(false)
const currentUploadedImage = ref('')

// 挂号表单响应式数据
const showAppointmentDialog = ref(false)
const appointmentForm = reactive({
  name: '',
  gender: '',
  age: '',
  department: '',
  idCard: '',
  date: '',
  timeSlot: ''
})

// 监听身份证号自动推断年龄和性别
watch(() => appointmentForm.idCard, (newVal) => {
  if (newVal && newVal.length === 18) {
    const birthYear = parseInt(newVal.substring(6, 10));
    const birthMonth = parseInt(newVal.substring(10, 12));
    const birthDay = parseInt(newVal.substring(12, 14));
    const genderCode = parseInt(newVal.substring(16, 17));

    // 推算性别：奇数为男，偶数为女
    appointmentForm.gender = genderCode % 2 === 0 ? '女' : '男';

    // 推算年龄
    const now = new Date();
    let age = now.getFullYear() - birthYear;
    if (now.getMonth() + 1 < birthMonth || (now.getMonth() + 1 === birthMonth && now.getDate() < birthDay)) {
      age--;
    }
    
    if (age >= 1 && age <= 120) {
      appointmentForm.age = age;
      ElMessage.success(`已根据身份证自动填入性别(${appointmentForm.gender})和年龄(${appointmentForm.age}岁)`);
    } else {
      appointmentForm.age = ''; // 不合理则清空
    }
  }
})

// 禁用过去的日期（保留今天可选）
const disabledDate = (time) => {
  const today = new Date()
  today.setHours(0, 0, 0, 0)
  return time.getTime() < today.getTime()
}

const submitAppointment = async () => {
  if (!appointmentForm.name || !appointmentForm.idCard || !appointmentForm.date || !appointmentForm.timeSlot || !appointmentForm.department || !appointmentForm.age || !appointmentForm.gender) {
    ElMessage.warning('请将基本信息（包含年龄、性别）填写完整')
    return
  }

  // 严格验证身份证长度为 18 位
  if (appointmentForm.idCard.length !== 18) {
    ElMessage.warning('身份证号必须为精确的 18 位字符，请检查后重新输入')
    return
  }
  
  // 验证选择的时间是否大于当前真实时间
  const startHour = parseInt(appointmentForm.timeSlot.split(':')[0], 10)
  const selectedDateObj = new Date(appointmentForm.date)
  selectedDateObj.setHours(startHour, 0, 0, 0)
  
  if (selectedDateObj.getTime() <= Date.now()) {
    ElMessage.warning('预约的时间段已经过期（或已为过去时间），请重新选择')
    return
  }

  try {
    const datePart = appointmentForm.date;
    const timePart = appointmentForm.timeSlot;

    // ----- 新增：模拟支付确认弹窗 -----
    try {
      await ElMessageBox.confirm(
        `本次挂号（${appointmentForm.department}）需缴纳挂号费 <strong style="color:red; font-size:18px;">50.00</strong> 元。<br/><br/>点击确认后，系统将为您跳转至<strong>支付宝沙盒支付中心</strong>。请准备好沙盒版支付宝APP或沙盒账号进行体验支付。`,
        '前往支付宝收银台',
        {
          confirmButtonText: '去支付 ￥50.00',
          cancelButtonText: '暂不支付',
          type: 'warning',
          dangerouslyUseHTMLString: true,
          center: true
        }
      )
    } catch (e) {
      ElMessage.info('已取消挂号付款')
      return
    }
    // ---------------------------------

    const res = await axios.post('/api/alipay/pay', {
      username: appointmentForm.name,
      gender: appointmentForm.gender,
      age: parseInt(appointmentForm.age),
      idCard: appointmentForm.idCard,
      department: appointmentForm.department,
      date: datePart,
      time: timePart
    })
    
    if (res.data.success && res.data.formHtml) {
      ElMessage.success('正在为您跳转至支付宝收银台...')
      showAppointmentDialog.value = false
      
      // 将支付宝返回的 HTML 表单插入页面并在当前标签页直接提交，跳转拉起收银台
      const div = document.createElement('div')
      div.innerHTML = res.data.formHtml
      document.body.appendChild(div)
      const form = div.querySelector('form')
      if (form) {
        form.submit()
      }
      
      // 注意：当前页面即将被完全重定向到支付宝，
      // 成功后的消息播报将由 onMounted 生命周期接管
      
      // 清空表单
      appointmentForm.name = ''
      appointmentForm.gender = ''
      appointmentForm.age = ''
      appointmentForm.department = ''
      appointmentForm.idCard = ''
      appointmentForm.date = ''
      appointmentForm.timeSlot = ''
    } else {
      ElMessage.error(res.data.message || '调用支付宝接口异常，请联系系统管理员检查秘钥配置')
    }
  } catch (err) {
    ElMessage.error('提交流程发生异常，请检查网络')
  }
}

onMounted(() => {
  const urlParams = new URLSearchParams(window.location.search)
  const outTradeNo = urlParams.get('out_trade_no')
  if (outTradeNo) {
    ElMessage.success({ message: '支付宝缴费完成，欢迎回来！', duration: 3000 })
    
    // 用流水号生成固定的排队号展示
    const sequenceNumber = parseInt(outTradeNo.substring(outTradeNo.length - 4), 16) % 99 + 1
    const formattedSeq = sequenceNumber.toString().padStart(3, '0')

    setTimeout(() => {
      messages.value.push({
        isUser: false,
        content: `🎉 恭喜！系统已收到您的付款。<br><br>交易单号：${outTradeNo}<br>您的就诊排队序号为：<strong style="color:red; font-size:1.2em;">第 ${formattedSeq} 号</strong>。<br>请妥善保管此序号并按时前往医院侯诊。您可以随时点击左下方“我的挂号”查看单据！`,
        isTyping: false,
        isThinking: false
      })
      scrollToBottom()
    }, 1000)

    // 清理 URL 参数防止刷新重复弹
    window.history.replaceState({}, document.title, window.location.pathname)
  }

  initUUID()
  // 移除 setInterval，改用手动滚动
  watch(messages, () => scrollToBottom(), { deep: true })
  
  if (!outTradeNo) {
    hello()
  }
})

const scrollToBottom = () => {
  if (messaggListRef.value) {
    messaggListRef.value.scrollTop = messaggListRef.value.scrollHeight
  }
}

const hello = () => {
  sendRequest('你好')
}

const sendMessage = () => {
  if (inputMessage.value.trim()) {
    sendRequest(inputMessage.value.trim())
    inputMessage.value = ''
  }
}

const sendRequest = (message) => {
  const allDepartments = [
    '内科学系', '口腔科', '呼吸与危重症医学科', '心内科', '感染内科', 
    '普通内科', '消化内科', '神经内科', '老年医学科', '肾内科', 
    '肿瘤内科', '重症医学科（内科ICUMICU）', '风湿免疫科'
  ]
  const appointmentKeywords = ['我想挂号', '我要挂号', '帮我挂号', '挂号', '预约门诊', '预约挂号', '我想挂', '我要挂', '给我挂', '帮我挂', '预约个']
  
  // 意图拦截：如果检测到挂号意图，直接弹出表单，不再走大模型对话
  let isAppointmentIntent = false;
  if (message.length < 25) {
    if (appointmentKeywords.some(keyword => message.includes(keyword))) {
      isAppointmentIntent = true;
    } else if ((message.includes('挂') || message.includes('预约')) && allDepartments.some(dept => message.includes(dept))) {
      // 例如用户说“今天能挂眼科吗”，包含“挂”字且包含了具体科室，也算作挂号意图
      isAppointmentIntent = true;
    }
  }

  if (isAppointmentIntent) {
    
    // ----- 智能提取科室逻辑 -----
    let preselectedDept = ''

    // 1. 先验证当前用户的这一句输入中是否直接提到了科室（例如：“帮我挂个外科”）
    for (const dept of allDepartments) {
      if (message.includes(dept)) {
        preselectedDept = dept;
        break;
      }
    }

    // 2. 如果当前没提到，往前搜索聊天记录，看 AI 最近推荐了什么科室
    if (!preselectedDept) {
      // 倒序遍历对话列表
      for (let i = messages.value.length - 1; i >= 0; i--) {
        const msg = messages.value[i];
        if (!msg.isUser) { 
          // 在 AI 的回复中寻找科室关键字
          for (const dept of allDepartments) {
            if (msg.content.includes(dept)) {
              preselectedDept = dept;
              break;
            }
          }
          if (preselectedDept) break; // 找到离当前最近的一个科室就跳出
        }
      }
    }

    // 将找到的科室预填入表单中
    if (preselectedDept) {
      appointmentForm.department = preselectedDept;
    }
    // ----------------------------

    const userMsg = { isUser: true, content: message, isTyping: false, isThinking: false }
    if(messages.value.length > 0) messages.value.push(userMsg)
    
    messages.value.push({
      isUser: false,
      content: preselectedDept ? `好的，系统已为您唤起预约挂号弹窗。已根据对话记录自动为您选择了 **${preselectedDept}**，请核对并填写您的详细信息。` : '好的，系统已为您唤起预约挂号弹窗，请您在表单中填写您的详细信息。',
      isTyping: false,
      isThinking: false
    })
    scrollToBottom()
    showAppointmentDialog.value = true
    return
  }

  isSending.value = true
  const userMsg = {
    isUser: true,
    content: message,
    isTyping: false,
    isThinking: false,
  }
  //第一条默认发送的用户消息”你好“不放入会话列表
  if(messages.value.length > 0){
    messages.value.push(userMsg)
  }


  // 添加机器人加载消息
  const botMsg = {
    isUser: false,
    content: '', // 增量填充
    isTyping: true, // 显示加载动画
    isThinking: false,
  }
  messages.value.push(botMsg)
  const lastMsg = messages.value[messages.value.length - 1]
  scrollToBottom()

  axios
    .post(
      '/api/xiaoyang/chat',
      { memoryId: uuid.value, message },
      {
        responseType: 'text', // 必须为合法值 "text"
        onDownloadProgress: (e) => {
          const fullText = e.event.target.responseText // 累积的完整文本
          let newText = fullText.substring(lastMsg.content.length)
          lastMsg.content += newText //增量更新
          console.log(lastMsg)
          scrollToBottom() // 实时滚动
        },
      }
    )
    .then(() => {
      // 流结束后隐藏加载动画
      messages.value.at(-1).isTyping = false
      isSending.value = false
    })
    .catch((error) => {
      console.error('流式错误:', error)
      messages.value.at(-1).content = '请求失败，请重试'
      messages.value.at(-1).isTyping = false
      isSending.value = false
    })
}

// 初始化 UUID
const initUUID = () => {
  let storedUUID = localStorage.getItem('user_uuid')
  if (!storedUUID) {
    storedUUID = uuidToNumber(uuidv4())
    localStorage.setItem('user_uuid', storedUUID)
  }
  uuid.value = storedUUID
}

const uuidToNumber = (uuid) => {
  let number = 0
  for (let i = 0; i < uuid.length && i < 6; i++) {
    const hexValue = uuid[i]
    number = number * 16 + (parseInt(hexValue, 16) || 0)
  }
  return number % 1000000
}

// 转换特殊字符
const convertStreamOutput = (output) => {
  return output
    .replace(/\n/g, '<br>')
    .replace(/\t/g, '&nbsp;&nbsp;&nbsp;&nbsp;')
    .replace(/&/g, '&amp;') // 新增转义，避免 HTML 注入
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
}

const newChat = () => {
  // 这里添加新会话的逻辑
  console.log('开始新会话')
  localStorage.removeItem('user_uuid')
  window.location.reload()
}

// ========== 语音输入功能 ==========
const initSpeechRecognition = () => {
  const SpeechRecognition = window.SpeechRecognition || window.webkitSpeechRecognition
  if (!SpeechRecognition) {
    console.warn('当前浏览器不支持语音识别')
    return
  }

  recognition = new SpeechRecognition()
  recognition.lang = 'zh-CN' // 中文语音识别
  recognition.continuous = false // 单次识别
  recognition.interimResults = true // 显示中间结果

  recognition.onresult = (event) => {
    let transcript = ''
    for (let i = 0; i < event.results.length; i++) {
      transcript += event.results[i][0].transcript
    }
    inputMessage.value = transcript
  }

  recognition.onend = () => {
    isRecording.value = false
  }

  recognition.onerror = (event) => {
    console.error('语音识别错误:', event.error)
    isRecording.value = false
    if (event.error === 'not-allowed') {
      ElMessage.error('请允许浏览器使用麦克风权限')
    } else if (event.error === 'no-speech') {
      ElMessage.warning('未检测到语音，请重试')
    } else {
      ElMessage.error('语音识别出错：' + event.error)
    }
  }
}

const toggleVoiceInput = () => {
  if (!recognition) {
    const SpeechRecognition = window.SpeechRecognition || window.webkitSpeechRecognition
    if (!SpeechRecognition) {
      ElMessage.error('当前浏览器不支持语音输入，请使用 Chrome 浏览器')
      return
    }
    initSpeechRecognition()
  }

  if (isRecording.value) {
    recognition.stop()
    isRecording.value = false
  } else {
    isRecording.value = true
    recognition.start()
  }
}

onUnmounted(() => {
  if (recognition) {
    recognition.stop()
  }
})

// ========== 图片上传功能 ==========
const beforeImageUpload = (file) => {
  const isImage = file.type.startsWith('image/')
  const isLt5M = file.size / 1024 / 1024 < 5

  if (!isImage) {
    ElMessage.error('只能上传图片文件！')
    return false
  }
  if (!isLt5M) {
    ElMessage.error('图片大小不能超过 5MB！')
    return false
  }
  return true
}

const handleImageUploadSuccess = (response) => {
  console.log('图片上传成功:', response)
  isUploading.value = false
  if (response && response.success && response.imageUrl) {
    currentUploadedImage.value = response.imageUrl

    // 添加用户消息，包含图片
    const userMsg = {
      isUser: true,
      content: '已上传图片，您可以输入相关问题或点击"分析图片"按钮',
      images: [response.imageUrl],
      isTyping: false,
      isThinking: false,
    }
    messages.value.push(userMsg)

    // 自动分析上传的图片
    analyzeImage(response.imageUrl)
  } else {
    console.error('图片上传响应格式错误:', response)
    ElMessage.error('图片上传失败：响应格式错误')
  }
}

const handleImageUploadError = (error) => {
  isUploading.value = false
  console.error('图片上传失败:', error)
  ElMessage.error('图片上传失败，请重试')
}

// 自定义上传方法
const customUpload = async ({ file }) => {
  isUploading.value = true
  const formData = new FormData()
  formData.append('file', file)

  try {
    const response = await axios.post('/api/xiaoyang/upload-image', formData, {
      headers: {
        'Content-Type': 'multipart/form-data'
      }
    })
    handleImageUploadSuccess(response.data)
  } catch (error) {
    isUploading.value = false
    console.error('图片上传失败:', error)
    ElMessage.error('图片上传失败，请重试')
  }
}

// 图片加载错误处理
const imageError = (event) => {
  console.error('图片加载失败:', event.target.src)
  event.target.src = 'data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iMjAwIiBoZWlnaHQ9IjIwMCIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIj4KICA8cmVjdCB3aWR0aD0iMTAwJSIgaGVpZ2h0PSIxMDAlIiBmaWxsPSIjZGRkIi8+CiAgPHRleHQgeD0iNTAlIiB5PSI1MCUiIGZvbnQtZmFtaWx5PSJBcmlhbCIgZm9udC1zaXplPSIxNCIgZmlsbD0iIzk5OSIgdGV4dC1hbmNob3I9Im1pZGRsZSIgZHk9Ii4zZW0iPkltYWdlIE5vdCBGb3VuZDwvdGV4dD4KPC9zdmc+'
}

const analyzeImage = (imageUrl) => {
  if (isAnalyzing.value) return
  console.log('开始分析图片:', imageUrl)

  isAnalyzing.value = true

  // 添加机器人加载消息
  const botMsg = {
    isUser: false,
    content: '',
    images: [imageUrl],
    isTyping: true,
    isThinking: false,
  }
  messages.value.push(botMsg)
  scrollToBottom()

  // 使用原生的 fetch api 替代 axios 以保证浏览器100%获取真实数据流，不受 XMLHttpRequest 缓冲限制
  fetch('/api/xiaoyang/analyze-image', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json'
    },
    body: JSON.stringify({
      memoryId: uuid.value,
      imageUrl: imageUrl,
      message: '请分析这张图片，如果与医疗相关，请回答相关问题；如果与医疗无关，请拒绝回答。'
    })
  })
    .then(async (response) => {
      if (!response.ok) {
        throw new Error('网络请求失败');
      }
      const reader = response.body.getReader();
      const decoder = new TextDecoder('utf-8');
      
      const typingQueue = []; // 打字机队列
      let isTypingActive = false;
      let fetchDone = false;

      // 从队列中逐字取出并显示的定时器函数
      const processQueue = () => {
        if (typingQueue.length > 0) {
          botMsg.content += typingQueue.shift();
          scrollToBottom();
          setTimeout(processQueue, 30); // 30毫秒输出一个字，可调大小改变速度
        } else {
          isTypingActive = false;
          // 如果网络请求也结束了，就关闭 loading
          if (fetchDone) {
            messages.value.at(-1).isTyping = false;
            isAnalyzing.value = false;
          }
        }
      };

      while (true) {
        const { value, done } = await reader.read();
        if (done) {
          fetchDone = true;
          if (!isTypingActive) {
            messages.value.at(-1).isTyping = false;
            isAnalyzing.value = false;
          }
          break;
        }
        if (value) {
          const chunk = decoder.decode(value, { stream: true });
          console.log('【图片分析】收到数据块:', chunk);
          
          // 使用扩展运算符拆分，确保 Emoji 不会被乱码截断
          const chars = [...chunk]; 
          typingQueue.push(...chars);
          
          // 如果打字机处于停止状态，唤醒它
          if (!isTypingActive) {
            isTypingActive = true;
            processQueue();
          }
        }
      }
    })
    .catch((error) => {
      console.error('图片分析错误:', error);
      messages.value.at(-1).content += '\n(图片分析失败，请重试)';
      messages.value.at(-1).isTyping = false;
      isAnalyzing.value = false;
    });
}

</script>
<style scoped>
.app-layout {
  display: flex;
  height: 100vh;
}

.sidebar {
  width: 200px;
  background-color: #f4f4f9;
  padding: 20px;
  display: flex;
  flex-direction: column;
  align-items: center;
}

.logo-section {
  display: flex;
  flex-direction: column;
  align-items: center;
}

.logo-text {
  font-size: 18px;
  font-weight: bold;
  margin-top: 10px;
}

.new-chat-button {
  width: 100%;
  margin-top: 20px;
}

.main-content {
  flex: 1;
  padding: 20px;
  overflow-y: auto;
}
.chat-container {
  display: flex;
  flex-direction: column;
  height: 100%;
}

.message-list {
  flex: 1;
  overflow-y: auto;
  padding: 10px;
  border: 1px solid #e0e0e0;
  border-radius: 4px;
  background-color: #fff;
  margin-bottom: 10px;
  display: flex;
  flex-direction: column;
}

.message {
  margin-bottom: 10px;
  padding: 10px;
  border-radius: 4px;
  display: flex;
  /* align-items: center; */
}

.user-message {
  max-width: 70%;
  background-color: #e1f5fe;
  align-self: flex-end;
  flex-direction: row-reverse;
}

.bot-message {
  max-width: 100%;
  background-color: #f1f8e9;
  align-self: flex-start;
}

.message-icon {
  margin: 0 10px;
  font-size: 1.2em;
}

.loading-dots {
  padding-left: 5px;
}

.dot {
  display: inline-block;
  margin-left: 5px;
  width: 8px;
  height: 8px;
  background-color: #000000;
  border-radius: 50%;
  animation: pulse 1.2s infinite ease-in-out both;
}

.dot:nth-child(2) {
  animation-delay: -0.6s;
}

@keyframes pulse {
  0%,
  100% {
    transform: scale(0.6);
    opacity: 0.4;
  }

  50% {
    transform: scale(1);
    opacity: 1;
  }
}
.input-container {
  display: flex;
  gap: 8px;
}

.input-container .el-input {
  flex: 1;
}

/* 图片上传样式 */
.image-upload {
  margin-right: 8px;
}

.uploading-btn {
  animation: pulse 1.5s ease-in-out infinite;
}

/* 消息中的图片样式 */
.message-image {
  margin-top: 10px;
  margin-bottom: 10px;
  position: relative;
  max-width: 300px;
}

.uploaded-image {
  width: 100%;
  height: auto;
  border-radius: 8px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
  display: block;
}

.image-actions {
  margin-top: 8px;
  text-align: center;
}

/* 语音录音按钮动画 */
.recording-btn {
  animation: recording-pulse 1.5s ease-in-out infinite;
}

@keyframes recording-pulse {
  0%, 100% {
    box-shadow: 0 0 0 0 rgba(245, 108, 108, 0.5);
  }
  50% {
    box-shadow: 0 0 0 8px rgba(245, 108, 108, 0);
  }
}

/* 媒体查询，当设备宽度小于等于 768px 时应用以下样式 */
@media (max-width: 768px) {
  .main-content {
    padding: 10px 0 10px 0;
  }
  .app-layout {
    flex-direction: column;
  }

  .sidebar {
    /* display: none; */
    width: 100%;
    flex-direction: row;
    justify-content: space-between;
    align-items: center;
    padding: 10px;
  }

  .logo-section {
    flex-direction: row;
    align-items: center;
  }

  .logo-text {
    font-size: 20px;
  }

  .logo-section img {
    width: 40px;
    height: 40px;
  }

  .new-chat-button {
    margin-right: 30px;
    width: auto;
    margin-top: 5px;
  }
}

/* 媒体查询，当设备宽度大于 768px 时应用原来的样式 */
@media (min-width: 769px) {
  .main-content {
    padding: 0 0 10px 10px;
  }

  .app-layout {
    display: flex;
    height: 100vh;
  }

  .sidebar {
    width: 200px;
    background-color: #f4f4f9;
    padding: 20px;
    display: flex;
    flex-direction: column;
    align-items: center;
  }

  .logo-section {
    display: flex;
    flex-direction: column;
    align-items: center;
  }

  .logo-text {
    font-size: 18px;
    font-weight: bold;
    margin-top: 10px;
  }

  .new-chat-button {
    width: 100%;
    margin-top: 20px;
  }
}
</style>
