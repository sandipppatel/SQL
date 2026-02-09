CREATE PROCEDURE [Beta_Usp_Career_IU_PrivacyPolicy_ContactUs]  
-- =============================================  
-- Author:  Apeksha Patel  
-- Create date: 10-June-2019  
-- Description: To insert contact-us page from Privacy policy  
--    exec [Beta_Usp_Career_IU_PrivacyPolicy_ContactUs]  
-- =============================================  
-- Add the parameters for the stored procedure here  
@PrivacyPolicyQuestionMasterID          INT           = 0,  
@Email         VARCHAR(255)  = NULL,  
@Description           VARCHAR(2000) = NULL,  
@CompanyID          TINYINT  = 1   
AS  
     BEGIN  
         -- SET NOCOUNT ON added to prevent extra result sets from  
         -- interfering with SELECT statements.  
         SET NOCOUNT ON;  
  
         -- Insert statements for procedure here  
         BEGIN TRY  
   DECLARE @PrivacyPolicyContactUsID INT = 0;  
             BEGIN TRANSACTION;  
  
             INSERT INTO PrivacyPolicyContactUs(PrivacyPolicyQuestionMasterID,Email,Description,DateCreated)  
             VALUES  
             (@PrivacyPolicyQuestionMasterID,  
              @Email,  
              @Description,  
              GETDATE()  
             );  
  
    SET @PrivacyPolicyContactUsID = CAST(IDENT_CURRENT('PrivacyPolicyContactUs') AS INT);  
                
    IF @PrivacyPolicyContactUsID <> 0 AND @PrivacyPolicyContactUsID IS NOT NULL  
    BEGIN  
     EXEC [Beta_Usp_Email_Insert_PrivacyPolicyContactUs]   
         @PrivacyPolicyContactUsID,  
         @PrivacyPolicyQuestionMasterID,  
         @Email,  
         @Description  
    END;  
  
    IF Exists(Select 1 from CandidateMaster WITH(NOLOCK) Where Email  = @Email)  
    BEGIN  
        DECLARE  @FlagID INT = 0 , @CandidateID INT = 0  
        Select @CandidateID  = CandidateID from CandidateMaster WITH(NOLOCK) Where Email  = @Email  
        SELECT @FlagID =  CASE WHEN @PrivacyPolicyQuestionMasterID =1 THEN 11  
            WHEN @PrivacyPolicyQuestionMasterID = 2 THEN 8  
            WHEN @PrivacyPolicyQuestionMasterID = 3 THEN -1  
            END  
        IF @FlagID  = -1   
         BEGIN       
          INSERT INTO CandidateFlag  
          (  
        CandidateID,  
        FlagID,  
        Comment,  
        CompanyID  
          )  
          VALUES (@CandidateID, 8 ,'Delete my Rangam account',@CompanyID)  
          ,(@CandidateID, 11 ,'Delete my Rangam account',@CompanyID)  
          ,(@CandidateID, 14 ,'Delete my Rangam account',@CompanyID)  
          ,(@CandidateID, 2 ,'Delete my Rangam account',@CompanyID)  
  
         END  
        IF @FlagID  = 8 --and @CompanyID = 12  
        BEGIN  
          
        --UPDATE CandidateResume SET ResumeContent = null where CandidateID = @CandidateID  
        --UPDATE DisplayCandidateResume SET HTMLResumeContent = null where CandidateID = @CandidateID  
        UPDATE SubmissionResume SET IsActive = 0 where CandidateID = @CandidateID  
  
        END  
        IF @FlagID  = 11 AND NOT EXISTS(SELECT 1 FROM CandidateFlag With(Nolock) WHERE  CandidateID= @CandidateID AND CompanyID=@CompanyID  AND FlagID = @FlagID)  
        BEGIN  
         INSERT INTO CandidateFlag  
          (  
        CandidateID,  
        FlagID,  
        Comment,  
        CompanyID  
          )  
          VALUES (@CandidateID, 11 ,'Remove/unsubscribe me from all Rangam mailing lists',@CompanyID)  
        END  
  
    END  
  
             COMMIT TRANSACTION;  
     IF @@TRANCOUNT = 0  
    BEGIN  
    SELECT *   FROM DBO.UDF_GetSPStatusAndMessage(1, 227);  
    END  
             --SELECT CAST(IDENT_CURRENT('PrivacyPolicyContactUs') AS INT);  
         END TRY  
         BEGIN CATCH  
             IF @@TRANCOUNT > 0  
                 ROLLBACK TRANSACTION;  
             EXEC uspErrorHandling;  
         END CATCH;  
         SET NOCOUNT OFF;  
     END;

GO

