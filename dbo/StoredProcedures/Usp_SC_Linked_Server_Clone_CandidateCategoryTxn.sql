


CREATE PROCEDURE [Usp_SC_Linked_Server_Clone_CandidateCategoryTxn]  
-- =============================================  
-- Author:  Haresh Kyada  
-- Create date: 7 DEC 2024  
-- Description: clone the candidate data  
-- =============================================  
@LinkID AS UNIQUEIDENTIFIER = NULL,  
@CCT_LinkID UNIQUEIDENTIFIER = NULL,  
@CCT_CandidateCategoryName varchar(200)=NULL,
@CompanyID INT =1  
AS  
BEGIN  
 SET NOCOUNT ON;  
 BEGIN TRY  
  DECLARE @CandidateID AS INT,@CandidateCategoryMasterID INT;  

 SELECT @CandidateID=CandidateID FROM CandidateMaster CM WITH(NOLOCK) WHERE LinkID=@LinkID AND CompanyID=@CompanyID
  SELECT @CandidateCategoryMasterID=CandidateCategoryMasterID FROM CandidateCategorymaster WITH(NOLOCK) WHERE CandidateCategoryName=@CCT_CandidateCategoryName  
  -- ================================================================================  
  -- Candidate CategoryTxn   
    
  -- ================================================================================  
  IF(@CandidateID>0 AND @CandidateCategoryMasterID>0)  
   BEGIN  
    IF (@CCT_LinkID IS NOT NULL)  
     BEGIN  
      IF NOT EXISTS (SELECT TOP 1 CandidateID  
       FROM CandidateCategoryTxn WITH (NOLOCK)  
       WHERE LinkID = @CCT_LinkID AND CandidateID=@CandidateID)  
       BEGIN  
        INSERT INTO CandidateCategoryTxn (CandidateCategoryMasterID,CandidateID,LinkID)  
        VALUES (@CandidateCategoryMasterID,@CandidateID,@CCT_LinkID );  
       END;  
      ELSE       
       BEGIN  
        UPDATE CandidateCategoryTxn  
        SET CandidateCategoryMasterID = @CandidateCategoryMasterID   
        WHERE LinkID = @CCT_LinkID   AND CandidateID=@CandidateID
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

