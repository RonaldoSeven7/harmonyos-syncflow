// 模拟数据接口
export interface AttendanceRecord {
  id: string;
  time: string;
  location: string;
  type: 'check_in' | 'check_out';
  status: 'normal' | 'late' | 'early';
}

export interface ApprovalItem {
  id: string;
  title: string;
  type: 'leave' | 'reimbursement' | 'out';
  status: 'pending' | 'approved' | 'rejected';
  date: string;
}

export interface ReportItem {
  id: string;
  date: string;
  content: string;
  type: 'daily' | 'weekly';
}

export class WorkService {
  // 模拟打卡
  static async clockIn(location: string): Promise<AttendanceRecord> {
    return new Promise((resolve) => {
      setTimeout(() => {
        const now = new Date();
        resolve({
          id: `att_${now.getTime()}`,
          time: now.toLocaleTimeString(),
          location: location,
          type: 'check_in',
          status: 'normal'
        });
      }, 1000);
    });
  }

  // 获取审批列表
  static async getApprovalList(): Promise<ApprovalItem[]> {
    return new Promise((resolve) => {
      setTimeout(() => {
        resolve([
          { id: '1', title: '年假申请', type: 'leave', status: 'pending', date: '2023-10-20' },
          { id: '2', title: '差旅报销', type: 'reimbursement', status: 'approved', date: '2023-10-15' },
          { id: '3', title: '外出拜访', type: 'out', status: 'rejected', date: '2023-10-10' }
        ]);
      }, 800);
    });
  }

  // 提交审批
  static async submitApproval(title: string, type: 'leave' | 'reimbursement' | 'out'): Promise<boolean> {
    return new Promise((resolve) => {
      setTimeout(() => {
        resolve(true);
      }, 1000);
    });
  }

  // 提交日报
  static async submitReport(content: string): Promise<boolean> {
    return new Promise((resolve) => {
      setTimeout(() => {
        resolve(true);
      }, 1000);
    });
  }
}
