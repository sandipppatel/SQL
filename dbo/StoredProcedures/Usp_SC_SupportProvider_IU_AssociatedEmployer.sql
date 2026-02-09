
CREATE PROCEDURE[Usp_SC_SupportProvider_IU_AssociatedEmployer]  
-- =============================================  
-- Author:  Ravisha Joshi  
-- Create date: 11-Aug-2023  
-- Description: to save employers who is referred for this company(supplier)  
-- =============================================  
-- Add the parameters for the stored procedure here  
/*  
----------------------------------------------------------------------------------------------------  
Update History :-  
----------------------------------------------------------------------------------------------------  
SrNo.                        UpdatedDate                    UpdatedBy                     Description  
1.  
*/  
@SupportProviderID INT = 0,  
@ClientReferralTxnId INT = 0,  
@ClientID INT = NULL,  
@CreatedOrModifiedBy INT = NULL,  
@IsActive BIT = 0,  
@CompanyUserID INT = NULL,  
@ApprovalStatusID INT = NULL,  
@Comments NVARCHAR(1000) = NULL,  
@ContractFilesATTACH CandidateSkillAssessment READONLY   
AS  
     BEGIN  
         -- SET NOCOUNT ON added to prevent extra result sets from  
         -- interfering with SELECT statements.  
         SET NOCOUNT ON;  
  
         -- Insert statements for procedure here  
         BEGIN TRY  
   DECLARE @ID INT = 0;  
   IF(@ClientReferralTxnId IS NULL)  
   BEGIN  
    SET @ClientReferralTxnId = 0;  
   END  
  
   IF(@ClientReferralTxnId = 0)  
   BEGIN  
    IF NOT EXISTS(SELECT 1 FROM ClientReferralTxn WITH(NOLOCK)   
            WHERE ClientID = @ClientID AND ReferredByCompanyID = @SupportProviderID)  
    BEGIN  
     INSERT INTO [dbo].[ClientReferralTxn]  
         ([ClientID]  
         ,[ReferredByCompanyID]  
         ,[CreatedDate]  
         ,[CreatedBy]  
         ,[IsActive]  
         ,[UserID])  
       VALUES  
          (@ClientID  
          ,@SupportProviderID  
          ,GETDATE()  
          ,@CreatedOrModifiedBy  
          ,@IsActive  
          ,@CompanyUserID)  
  
     SET @ID = IDENT_CURRENT('ClientReferralTxn');  
     SET @ClientReferralTxnId = @ID;  
    END      
  
    IF (@ID <> 0 AND @ID IS NOT NULL)  
    BEGIN   
       
     INSERT INTO [ClientReferralStatusTxn]  
          ([ClientReferralTxnId]  
          ,[AssociatedEmployerStatusMasterID]  
          ,[Comments]  
          ,[CreatedBy]  
          ,[CreatedDate])  
       VALUES  
          (@ID  
          ,@ApprovalStatusID  
          ,@Comments  
          ,@CreatedOrModifiedBy  
          ,GETDATE())  
            
    END  
   END  
   ELSE  
   BEGIN  
      
    UPDATE [dbo].[ClientReferralTxn]  
       SET [ClientID] = @ClientID  
       ,[IsActive] = @IsActive  
       ,[ModifiedBy] = @CreatedOrModifiedBy  
       ,[ModifiedDate] = GETDATE()  
       ,[UserID] = @CompanyUserID  
     WHERE ClientReferralTxnId = @ClientReferralTxnId   
  
     IF EXISTS(SELECT 1 FROM ClientReferralStatusTxn WITH (NOLOCK)  
       WHERE ClientReferralTxnId = @ClientReferralTxnId)  
     BEGIN  
     UPDATE [dbo].[ClientReferralStatusTxn]  
        SET [AssociatedEmployerStatusMasterID] = @ApprovalStatusID  
        ,[Comments] = @Comments  
        ,[ModifiedBy] = @CreatedOrModifiedBy  
        ,[ModifiedDate] = GETDATE()  
      WHERE ClientReferralTxnId = @ClientReferralTxnId  
  
     END  
     ELSE  
     BEGIN  
       
     INSERT INTO [dbo].[ClientReferralStatusTxn]  
          ([ClientReferralTxnId]  
          ,[AssociatedEmployerStatusMasterID]  
          ,[Comments]  
          ,[CreatedBy]  
          ,[CreatedDate])  
       VALUES  
          (@ClientReferralTxnId  
          ,@ApprovalStatusID  
          ,@Comments  
          ,@CreatedOrModifiedBy  
          ,GETDATE())  
     END  
  
   END  
   IF ((SELECT TOP 1 FileContent FROM @ContractFilesATTACH) IS NOT NULL   
    AND @ClientReferralTxnId <> 0 AND @ClientReferralTxnId IS NOT NULL)   
   BEGIN  
     
    INSERT INTO [dbo].[ClientReferralDocumentTxn]  
         ([ClientReferralTxnId]  
         ,[IsActive]  
         ,[CreatedBy]  
         ,[CreatedDate]  
         ,[FileName]  
         ,[FileContent]  
         ,[FileType]  
         ,[FileExtention])  
      SELECT  
         @ClientReferralTxnId  
         ,1  
         ,@CreatedOrModifiedBy  
         ,GETDATE()  
         ,FileName  
         ,FileContent  
         ,FileType  
         ,FileExtention  
      FROM  @ContractFilesATTACH;  
            
   END  
  
   SELECT @ClientReferralTxnId;  
         END TRY  
         BEGIN CATCH  
             EXEC uspErrorHandling;  
         END CATCH;  
         SET NOCOUNT ON;  
     END;

GO

