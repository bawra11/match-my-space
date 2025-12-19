class ApiEndpoints {
  static const baseUrl = 'https://api.matchmyspace.in';

  // Authentication
  static const loginUser = '$baseUrl/api/Member/loginUser';
  static const loginDesigner = '$baseUrl/api/Member/loginDesigner';
  static const refreshToken = '$baseUrl/token';

  // Registration
  static const registerUser = '$baseUrl/api/Member/insertUser';
  static const registerDesigner = '$baseUrl/api/Member/insertDesigner';

  // User Data
  static const getUserData = '$baseUrl/api/Member/getUserData/';
  static const getDesignerData = '$baseUrl/api/Member/getDesignerData/';

  // AI Chat
  static const askAI = '$baseUrl/api/AiChat/askAI';
}

