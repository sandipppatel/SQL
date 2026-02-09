
CREATE PROCEDURE[Usp_SC_SupportProvider_ApproveDecline_CandidateConnect]  
-- =============================================  
-- Author  : Shilpa Kulkarni  
-- Create date : 16-07-2023  
-- Description : Insert Candidate Company Mapping Approve Decline  
-- =============================================  
@SupportProviderCandidateConnectionID int = 0,  
@StatusID int = 0,  
@UserID int = 0,  
@Description varchar(255) = null  
AS  
BEGIN  
 BEGIN TRY  
 SET NOCOUNT ON;   
 BEGIN  
  DECLARE @IsValid bit = 0;  
  IF (@SupportProviderCandidateConnectionID > 0)  
   BEGIN  
    SELECT @IsValid = StatusID  
    FROM SupportProviderCandidateConnection WITH (NOLOCK)  
    WHERE SupportProviderCandidateConnectionID = @SupportProviderCandidateConnectionID AND StatusID IN (1);    
  
    DECLARE @IsActive BIT=1  
  
    IF(@StatusID=3) --declined  
     BEGIN  
      SET @IsActive=0  
     END  
    IF (@SupportProviderCandidateConnectionID > 0 AND @IsValid = 1)  
      BEGIN  
      UPDATE [dbo].SupportProviderCandidateConnection  
      SET  
       [StatusID] = @StatusID,  
       [IsActive]=@IsActive,  
       [ModifiedDate] = GETDATE()  
      WHERE SupportProviderCandidateConnectionID = @SupportProviderCandidateConnectionID;  
  
      INSERT INTO [dbo].[SupportProviderCandidateConnectionTxn]  
          ([SupportProviderCandidateConnectionID]  
          ,[StatusID]  
          ,[ApproveDeclineBy]  
          ,[ApproveDeclineDate]  
          ,[Description])  
       VALUES  
          (@SupportProviderCandidateConnectionID 
          ,@StatusID  
          ,@UserID  
          ,GETDATE()  
          ,@Description)  
      SELECT SCOPE_IDENTITY()         
     END  
    else  
     select -1  
   END  
 END        
END TRY         
  BEGIN CATCH  
   EXEC dbo.uspErrorHandling   
END CATCH;  
END

GO

