 class CategoryManager {
   static const Map<String, List<String>> defaultCategories = {
     '餐饮美食': ['早餐', '午餐', '晚餐', '外卖', '水果', '零食饮料', '聚餐宴请', '咖啡奶茶'],
     '交通出行': ['公交地铁', '出租车/网约车', '飞机/高铁', '加油', '停车费', '维修保养'],
     '居住生活': ['房租', '水费', '电费', '燃气费', '物业费', '日用品', '家居维修'],
     '购物消费': ['服装鞋帽', '数码电器', '美妆护肤', '书籍文具', '家居装饰'],
     '娱乐休闲': ['电影', '游戏充值', '运动健身', '旅游出行', '聚会娱乐'],
     '医疗健康': ['门诊挂号', '药品', '体检', '牙科', '保健品'],
     '学习教育': ['课程培训', '考试报名', '书籍资料', '学费'],
     '人情社交': ['红包', '礼物', '随礼份子', '请客'],
   };
 
   static final List<String> level1List = defaultCategories.keys.toList();
 
   static List<String> getLevel2(String level1) {
     return defaultCategories[level1] ?? [];
   }
 
   static String getIcon(String category) {
     const icons = {
       '餐饮美食': '🍜',
       '交通出行': '🚗',
       '居住生活': '🏠',
       '购物消费': '🛍️',
       '娱乐休闲': '🎮',
       '医疗健康': '🏥',
       '学习教育': '📚',
       '人情社交': '🎁',
     };
     return icons[category] ?? '💰';
   }
 }
