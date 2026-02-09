


CREATE PROCEDURE [Usp_SC_Linked_Server_Clone_CandidateJobtypeTxn]  
-- =============================================  
-- Author:  Haresh Kyada  
-- Create date: 7 DEC 2024  
-- Description: clone the candidate data  
-- =============================================  
@LinkID AS UNIQUEIDENTIFIER = NULL,  
@CJ_LinkID UNIQUEIDENTIFIER = NULL,  
@CJ_JobType varchar(250)=NULL ,
@CompanyID INT =1   
AS  
BEGIN  
 SET NOCOUNT ON;  
 BEGIN TRY  
  DECLARE @CandidateID AS INT,@JobTypeID INT;  
  SELECT @CandidateID=CandidateID FROM CandidateMaster CM WITH(NOLOCK) WHERE LinkID=@LinkID AND CompanyID=@CompanyID
  SELECT @JobTypeID=JobTypeID FROM JobTypeMaster WITH(NOLOCK) WHERE JobTypeText=@CJ_JobType  
  -- ================================================================================  
  -- Candidate Education  
  -- ================================================================================  
  IF(@CandidateID>0 AND @JobTypeID>0)  
   BEGIN  
    IF (@CJ_LinkID IS NOT NULL)  
     BEGIN  
      IF NOT EXISTS (SELECT TOP 1 CandidateID  
       FROM CandidateJobtypeTxn WITH (NOLOCK)  
       WHERE LinkID = @CJ_LinkID AND CandidateID=@CandidateID)  
       BEGIN  
        INSERT INTO CandidateJobtypeTxn (CandidateID,JobTypeID,LinkID,CompanyID)  
        VALUES (@CandidateID, @JobTypeID,@CJ_LinkID,@CompanyID);  
       END;  
      ELSE       
       BEGIN  
        UPDATE CandidateJobtypeTxn  
        SET JobTypeID = @JobTypeID   
        WHERE LinkID = @CJ_LinkID  AND CandidateID=@CandidateID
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

