import { image } from '@kit.ImageKit';
import { picker } from '@kit.CoreFileKit';
import { fileIo } from '@kit.CoreFileKit'; // 引入 fileIo 用于获取文件大小
import { Logger } from './Logger';
import { PermissionUtil } from './PermissionUtil';
import { PermissionType } from '../types';
import { promptAction } from '@kit.ArkUI';

// ==========================================
// 接口定义 (必须放在 Class 外部)
// ==========================================

/**
 * 图片预览选项接口
 */
export interface PreviewOptions {
  uris: Array<string>;
  currentIndex: number;
}

/**
 * 图片信息接口
 */
export interface ImageInfo {
  width: number;
  height: number;
  size: number;
  mimeType?: string;
}

// ==========================================
// 工具类实现
// ==========================================

/**
 * 相机工具类
 * * 封装鸿蒙系统的相机和相册功能，提供拍照和选择图片的API。
 */
export class CameraUtil {

  /**
   * 拍照
   * * 注意：使用 PhotoViewPicker 拉起系统选择器，用户可以在其中选择"拍照"。
   * 这种方式不需要应用申请 CAMERA 权限，由系统选择器处理。
   * * @returns Promise，成功返回图片URI，失败返回null
   */
  static async takePhoto(): Promise<string | null> {
    try {
      // 1. 启动照片选择器（配置为拍照模式或直接进入选择）
      const photoPicker = new picker.PhotoViewPicker();
      const photoSelectOptions = new picker.PhotoSelectOptions();
      photoSelectOptions.MIMEType = picker.PhotoViewMIMETypes.IMAGE_TYPE;
      photoSelectOptions.maxSelectNumber = 1;

      // 提示：虽然方法名叫 takePhoto，但在鸿蒙 Picker API 中，
      // 通常是拉起相册，相册里有"拍照"按钮。
      // 如果需要直接进入相机界面，需要使用 cameraPicker (需要 API 11+ 且支持并不完全统一)
      // 这里保持使用最通用的 PhotoViewPicker
      const photoSelectResult = await photoPicker.select(photoSelectOptions);

      if (photoSelectResult && photoSelectResult.photoUris && photoSelectResult.photoUris.length > 0) {
        const imageUri = photoSelectResult.photoUris[0];
        Logger.info('获取照片成功', { uri: imageUri });
        return imageUri;
      }

      Logger.warn('用户取消了拍照/选择');
      return null;
    } catch (error) {
      Logger.error('拍照/选择失败', error);
      await promptAction.showToast({
        message: '操作失败，请重试',
        duration: 2000
      });
      return null;
    }
  }

  /**
   * 从相册选择图片
   * * @param maxCount - 最多选择图片数量（默认1）
   * @returns Promise，成功返回图片URI数组，失败返回空数组
   */
  static async pickImageFromGallery(maxCount: number = 1): Promise<string[]> {
    try {
      const photoPicker = new picker.PhotoViewPicker();
      const photoSelectOptions = new picker.PhotoSelectOptions();
      photoSelectOptions.MIMEType = picker.PhotoViewMIMETypes.IMAGE_TYPE;
      photoSelectOptions.maxSelectNumber = maxCount;

      const photoSelectResult = await photoPicker.select(photoSelectOptions);

      if (photoSelectResult && photoSelectResult.photoUris && photoSelectResult.photoUris.length > 0) {
        Logger.info(`从相册选择了${photoSelectResult.photoUris.length}张图片`);
        return photoSelectResult.photoUris;
      }

      Logger.info('未选择图片');
      return [];
    } catch (error) {
      Logger.error('从相册选择图片失败', error);
      await promptAction.showToast({
        message: '选择图片失败，请重试',
        duration: 2000
      });
      return [];
    }
  }

  /**
   * 预览图片逻辑
   * * 注意：鸿蒙原生没有直接的 "API 调用式" 全屏预览。
   * 通常做法是路由跳转到应用内的一个 PreviewPage。
   * 此方法仅作为数据处理或占位，实际 UI 动作需在 Component 中处理。
   */
  static async previewImage(uri: string, uris?: string[]): Promise<boolean> {
    try {
      const targetUris = (uris && uris.length > 0) ? uris : [uri];
      const index = targetUris.indexOf(uri);

      Logger.info('请求预览图片', {
        count: targetUris.length,
        currentIndex: index >= 0 ? index : 0
      });

      // TODO: 这里应该实现路由跳转，例如：
      // router.pushUrl({ url: 'pages/ImagePreviewPage', params: { uris: targetUris, index: index } });

      return true;
    } catch (error) {
      Logger.error('图片预览请求失败', error);
      return false;
    }
  }

  /**
   * 获取图片信息
   * 获取图片的尺寸、大小等信息
   * * @param uri - 图片URI
   * @returns Promise，成功返回图片信息，失败返回null
   */
  static async getImageInfo(uri: string): Promise<ImageInfo | null> {
    let imageSource: image.ImageSource | null = null;
    let file: fileIo.File | null = null;
    try {
      // 1. 获取图片尺寸信息
      imageSource = image.createImageSource(uri);
      const imageInfo = await imageSource.getImageInfo();

      // 2. 获取文件大小 (通过 fileIo)
      let size = 0;
      try {
        file = await fileIo.open(uri, fileIo.OpenMode.READ_ONLY);
        const stat = await fileIo.stat(file.fd);
        size = stat.size;
      } catch (fsError) {
        Logger.warn('获取文件大小失败，将默认为0', fsError);
      }

      const info: ImageInfo = {
        width: imageInfo.size.width,
        height: imageInfo.size.height,
        size: size,
        mimeType: 'image/jpeg' // 默认为jpeg，实际可从imageInfo中解析
      };

      Logger.debug('获取图片信息成功', info);
      return info;
    } catch (error) {
      Logger.error('获取图片信息失败', error);
      return null;
    } finally {
      // 释放资源
      if (imageSource) {
        imageSource.release();
      }
      if (file) {
        fileIo.closeSync(file);
      }
    }
  }

  /**
   * 压缩图片
   * * @param uri - 原始图片URI
   * @param quality - 压缩质量（0-100，默认80）
   * @returns Promise，成功返回压缩后的图片数据(ArrayBuffer)或保存的新路径，这里演示返回 ArrayBuffer
   */
  static async compressImage(
    uri: string,
    quality: number = 80
  ): Promise<ArrayBuffer | null> {
    let imageSource: image.ImageSource | null = null;
    let imagePacker: image.ImagePacker | null = null;

    try {
      imageSource = image.createImageSource(uri);
      imagePacker = image.createImagePacker();

      const packingOptions: image.PackingOption = {
        format: 'image/jpeg',
        quality: quality
      };

      // 执行压缩，获取 ArrayBuffer
      const data: ArrayBuffer = await imagePacker.packing(imageSource, packingOptions);

      Logger.info(`图片压缩成功，原大小未知 -> 压缩后大小: ${data.byteLength}`);

      // 注意：如果需要返回文件路径，这里需要通过 fileIo 将 data 写入到一个临时文件中
      // 为了保持纯净，这里返回二进制数据
      return data;

    } catch (error) {
      Logger.error('图片压缩失败', error);
      return null;
    } finally {
      if (imageSource) {
        imageSource.release();
      }
      if (imagePacker) {
        imagePacker.release();
      }
    }
  }
}