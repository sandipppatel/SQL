CREATE PROCEDURE [dbo].[Usp_Cms_IU_Campaigns]  
-- =============================================  
-- Author : Nehal T  
-- Create date : 5/7/2025  
-- Description : Insert Campaigns  
-- =============================================  
  @CampaignId INT=0  
 ,@CampaignName NVARCHAR(200)= NULL  
 ,@CampaignType NVARCHAR(20) = NULL  
 ,@SendMethod NVARCHAR(20) = NULL  
 ,@ScheduledAt DATETIME = NULL  
 ,@CreatedBy NVARCHAR(100)= NULL  
 ,@CreatedAt DATETIME  
 ,@EmailTemplateId INT = NULL  
 ,@SmsTemplateId INT = NULL  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  DECLARE @ID INT  
  IF(@CampaignName<>'' and @CampaignName is not null)  
  BEGIN  
   IF (@CampaignId =0 or NOT EXISTS (SELECT 1 FROM [dbo].[Cms_Campaigns] WHERE CampaignId = @CampaignId))  
   BEGIN  
    INSERT INTO [dbo].[Cms_Campaigns] (  
     CampaignName  
     ,CampaignType  
     ,SendMethod  
     ,ScheduledAt  
     ,CreatedBy  
     ,CreatedAt  
     )  
    VALUES (  
     RTRIM(LTRIM(@CampaignName))  
     ,RTRIM(LTRIM(@CampaignType))  
     ,RTRIM(LTRIM(@SendMethod))  
     ,@ScheduledAt  
     ,@CreatedBy  
     ,GetDate()  
     )  
  
    SET @ID = IDENT_CURRENT('[dbo].[Cms_Campaigns]')  
  
    If(@ID != 0)  
    BEGIN  
     
  
     INSERT INTO [dbo].[Cms_Campaign_Templates_Map] (  
      CampaignId  
      ,EmailTemplateId  
      ,SMSTemplateId  
      )  
     VALUES (  
      @ID  
      ,@EmailTemplateId  
      ,@SmsTemplateId  
      )  
    END  
   END  
   ELSE  
   BEGIN  
    UPDATE [dbo].[Cms_Campaigns]  
    SET @CampaignName = RTRIM(LTRIM(@CampaignName))  
     ,CampaignType = RTRIM(LTRIM(@CampaignType))  
     ,SendMethod = RTRIM(LTRIM(@SendMethod))  
     ,ScheduledAt = @ScheduledAt  
     ,CreatedBy = RTRIM(LTRIM(@CreatedBy))  
    WHERE CampaignId = @CampaignId  
  
    SET @ID = @CampaignId  
   END  
  END  
  SELECT @ID  
  
 END TRY  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

