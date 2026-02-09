


--UPDATE CandidateIntakeTxn SET IsIntakeCompleted=0 WHERE CandidateIntakeTxnID=5260
CREATE PROCEDURE[Usp_SC_IU_CandidateContactAttemptDates]   
-- =============================================  
-- Author:  Jaimin Patel  
-- Create date: 06/12/2024  
-- Description: To save contact Attempts dates for the candidateID  
-- EXEC Usp_IU_CandidateNoResponce 0,0  
-- ========================================================   
-- =============================================  
@CandidateID INT = 0,  
@FirtsAttemptDate DATETIME = NULL,  
@SecondAttemptDate DATETIME = NULL,  
@ThirdAttemptDate DATETIME = NULL,  
@UserID   INT = 0  
AS  
BEGIN
 SET NOCOUNT ON;  
  
  BEGIN TRY  
  DECLARE @ID INT = 0;  
  IF (@CandidateID <> 0)  
  BEGIN  
   IF NOT EXISTS (SELECT 1 FROM CandidateIntakeTxn WHERE CandidateID = @CandidateID)  
   BEGIN  
INSERT INTO CandidateIntakeTxn(
            CandidateID
            ,IsIntakeCompleted
            ,IntakerName
            ,IntakeDate
            ,CreatedBy
            ,CreatedDate
            ,ModifiedBy
            ,ModifiedDate
            ,LinkID
            ,FirtsAttemptDate
            ,SecondAttemptDate
            ,ThirdAttemptDate
            ,NoResponse
            ,FirstAttemptBy
            ,SecondAttemptBy
            ,ThirdAttemptBy
            ,NoResponseBy
            ,NoResponseDate
            )
             VALUES  
                (@CandidateID   
	            ,NULL
	            ,NULL
	            ,NULL
                ,@UserID  
                ,GETDATE()  
	            ,NULL
	            ,NULL
	            ,NULL
                ,@FirtsAttemptDate  
	            ,@SecondAttemptDate 
	            ,@ThirdAttemptDate 
	            ,0
                ,CASE WHEN @FirtsAttemptDate IS NOT NULL THEN @UserID  
                      ELSE NULL  
                 END       
                ,CASE WHEN @SecondAttemptDate IS NOT NULL THEN @UserID  
                      ELSE NULL  
                 END      
                ,CASE WHEN @ThirdAttemptDate IS NOT NULL THEN @UserID  
                      ELSE NULL  
                 END
	             ,NULL
	             ,NULL)
  	            
    SET @ID = IDENT_CURRENT('CandidateIntakeTxn');  
   END  
   ELSE  
   BEGIN  
    IF EXISTS (SELECT 1 FROM CandidateIntakeTxn WHERE CandidateID = @CandidateID AND (FirtsAttemptDate <> @FirtsAttemptDate OR FirtsAttemptDate IS NULL))   
    BEGIN  
  
     UPDATE [dbo].[CandidateIntakeTxn]  
        SET [ModifiedBy] = @UserID  
        ,[ModifiedDate] = GETDATE()  
        ,[FirtsAttemptDate] = @FirtsAttemptDate  
        ,[FirstAttemptBy] = CASE WHEN @FirtsAttemptDate IS NOT NULL THEN @UserID  
             ELSE NULL  
             END  
      WHERE [CandidateID] = @CandidateID   
           
    END   
  
    IF EXISTS (SELECT 1 FROM CandidateIntakeTxn WHERE CandidateID = @CandidateID AND (SecondAttemptDate <> @SecondAttemptDate OR SecondAttemptDate  IS NULL))   
    BEGIN  
  
     UPDATE [dbo].[CandidateIntakeTxn]  
        SET [ModifiedBy] = @UserID  
        ,[ModifiedDate] = GETDATE()  
        ,[SecondAttemptDate] = @SecondAttemptDate  
        ,[SecondAttemptBy] = CASE WHEN @SecondAttemptDate IS NOT NULL THEN @UserID  
              ELSE NULL  
              END  
      WHERE [CandidateID] = @CandidateID   
           
    END  
  
    IF EXISTS (SELECT 1 FROM CandidateIntakeTxn WHERE CandidateID = @CandidateID AND (ThirdAttemptDate <> @ThirdAttemptDate OR ThirdAttemptDate IS NULL ))   
    BEGIN  
  
     UPDATE [dbo].[CandidateIntakeTxn]  
        SET [ModifiedBy] = @UserID  
        ,[ModifiedDate] = GETDATE()  
        ,[ThirdAttemptDate] = @ThirdAttemptDate  
        ,[ThirdAttemptBy] = CASE WHEN @ThirdAttemptDate IS NOT NULL THEN @UserID  
              ELSE NULL  
              END  
      WHERE [CandidateID] = @CandidateID   
           
    END  
      
    SELECT  @ID = CandidateIntakeTxnID FROM CandidateIntakeTxn WHERE [CandidateID] = @CandidateID  
  
   END  
   SELECT @ID;  
  END  
    
  END TRY  
    BEGIN CATCH  
  IF(@@ERROR <> 0)  
   EXEC uspErrorHandling;  
    END CATCH;  
  
 SET NOCOUNT OFF;  
END

GO

