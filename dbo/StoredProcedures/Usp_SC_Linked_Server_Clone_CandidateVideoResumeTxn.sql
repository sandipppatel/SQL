
CREATE PROCEDURE [Usp_SC_Linked_Server_Clone_CandidateVideoResumeTxn]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: -02 JAN 2025
-- Description:	clone the candidate data
-- =============================================
@LinkID AS UNIQUEIDENTIFIER = NULL,
@CVR_LinkID UNIQUEIDENTIFIER=NULL ,
@CVR_VideoUrl  VARCHAR(500) =NULL,
@CompanyID INT =1    
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @CandidateID AS INT;
		SELECT @CandidateID=CandidateID FROM CandidateMaster CM WITH(NOLOCK) WHERE LinkID=@LinkID AND CompanyID=@CompanyID
		

IF(@CandidateID>0)  
   BEGIN  
    IF (@CVR_LinkID IS NOT NULL)  
     BEGIN  
      IF NOT EXISTS (SELECT TOP 1 1  
       FROM CandidateVideoResumeTxn WITH (NOLOCK)  
       WHERE LinkID = @CVR_LinkID AND CandidateID=@CandidateID)  
       BEGIN  
        INSERT INTO CandidateVideoResumeTxn (CandidateID,VideoUrl,LinkID)  
        VALUES (@CandidateID, @CVR_VideoUrl,@CVR_LinkID);  
       END;  
      ELSE       
       BEGIN  
        UPDATE CandidateVideoResumeTxn  
        SET VideoUrl=@CVR_VideoUrl		
        WHERE LinkID = @CVR_LinkID  AND CandidateID=@CandidateID
       END;  
     END;  
   END    
	
	END TRY
	BEGIN CATCH		
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

