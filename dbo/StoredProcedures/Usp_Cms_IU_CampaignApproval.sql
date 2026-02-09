
    
    
CREATE PROCEDURE [dbo].[Usp_Cms_IU_CampaignApproval]    
-- =============================================    
-- Author : Nehal T    
-- Create date : 5/28/2025    
-- Description : Campaign To Approve    
-- =============================================    
 @ApprovalId INT = 0    
 ,@CampaignId INT=0    
 ,@ApprovedBy NVARCHAR(100)    
 ,@ApprovalDate DATETIME    
 ,@ApprovalStatus INT    
 ,@ApprovedDate DATETIME     
AS    
BEGIN    
 BEGIN TRY    
  SET NOCOUNT ON;    
    
  DECLARE @ID INT    
   IF (@ApprovalId =0 or NOT EXISTS (SELECT 1 FROM [dbo].[Cms_CampaignApproval] WHERE ApprovalId = @ApprovalId))    
   BEGIN    
    INSERT INTO [dbo].[Cms_CampaignApproval] (    
     CampaignId    
     ,ApprovedBy    
     ,ApprovalDate    
     ,ApprovalStatus    
     ,ApprovedDate    
     )    
    VALUES (    
      @CampaignId    
     ,@ApprovedBy    
     ,@ApprovalDate    
     ,@ApprovalStatus    
     ,NULL    
     )    
    
    SET @ID = IDENT_CURRENT('[dbo].[Cms_CampaignApproval]')    
   END    
   ELSE    
   BEGIN    
    UPDATE [dbo].[Cms_CampaignApproval]    
    SET CampaignId = @CampaignId    
     ,ApprovedBy = RTRIM(LTRIM(@ApprovedBy))    
     ,ApprovalDate = @ApprovalDate    
     ,ApprovalStatus= RTRIM(LTRIM(@ApprovalStatus))    
     ,ApprovedDate = @ApprovedDate    
    WHERE ApprovalId = @ApprovalId    
    
    SET @ID = @ApprovalId    
   END    
  SELECT @ID    
    
 END TRY    
 BEGIN CATCH    
  EXEC dbo.Usperrorhandling    
 END CATCH;    
END

GO

