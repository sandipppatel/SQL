    
CREATE PROCEDURE [dbo].[Usp_SC_I_CandidateJobCollectionTxn]      
-- =============================================      
-- Author:  Suchit Khunt      
-- Create date: 11-11-2025      
-- Description: Add data in Candidate Job Collection Txn      
/* EXEC Usp_SC_I_CandidateJobCollectionTxn    
     @JobCollectionID = 2001,    
     @CandidateID = 2921,    
     @CompanyName = 'Tata Consultancy Services',    
     @JobTitle = 'Software Engineer',    
     @Source = 'LinkedIn',    
     @Location = 'Ahmedabad',    
     @ZipCode = '380015',    
     @Description = 'Backend developer role in .NET and SQL',    
     @URL = 'https://www.tcs.com/jobs/software-engineer',    
     @IsExpired = 0,    
     @ExpirationDate = '2025-12-31',    
     @IsJobCreatedByCandidate = 0,    
     @LinkedAuditLogID = 10,    
     @UserID = 2921;*/    
-- =============================================      
@JobCollectionID              INT,      
@CandidateID                   INT,      
@CompanyName                   VARCHAR(200),      
@JobTitle                      VARCHAR(200),      
@Source                        VARCHAR(200),      
@Location                      VARCHAR(200),      
@ZipCode                       VARCHAR(20),      
@Description                   VARCHAR(MAX),      
@URL                           VARCHAR(500),      
@IsExpired                     BIT,      
@ExpirationDate                DATETIME,      
@IsJobCreatedByCandidate       BIT,      
@LinkedAuditLogID              INT,      
@UserID                   INT      
AS      
BEGIN      
SET NOCOUNT ON;      
 BEGIN TRY      
        
  DECLARE @ExistingID INT;      
      
	  IF(@IsExpired IS NULL)
	  BEGIN
			SET @IsExpired = 0;
	  END;

    -- Check if record already exists   
 IF @IsJobCreatedByCandidate = 0  
 BEGIN  
  SELECT @ExistingID = CandidateJobCollectionTxnID      
    FROM CandidateJobCollectionTxn      
    WHERE CandidateID = @CandidateID      
      AND JobCollectionID = @JobCollectionID;   
 END;   
      
    -- If exists, return existing ID      
    IF @ExistingID IS NOT NULL      
    BEGIN      
        SELECT @ExistingID AS CandidateJobCollectionTxnID;      
        RETURN;      
    END      
 BEGIN TRANSACTION;      
    -- Insert new record      
    INSERT INTO CandidateJobCollectionTxn      
    (      
        JobCollectionID,      
        CandidateID,      
        CompanyName,      
        JobTitle,      
        Source,      
        Location,      
        ZipCode,      
        Description,      
        URL,      
        IsExpired,      
        ExpirationDate,      
        IsJobCreatedByCandidate,      
        LinkedAuditLogID,      
        IsActive,      
        CreatedDate,      
        CreatedBy,       
        LinkID      
    )      
    VALUES      
    (      
        @JobCollectionID,      
        @CandidateID,      
        @CompanyName,      
        @JobTitle,      
        @Source,      
        @Location,      
        @ZipCode,      
        @Description,      
        @URL,      
        @IsExpired,      
        @ExpirationDate,      
        @IsJobCreatedByCandidate,      
        @LinkedAuditLogID,      
        1,      
        GETDATE(),      
        @UserID,       
        NEWID()      
    );      
      
         
  COMMIT TRANSACTION;       
   -- Return the newly created ID      
    SELECT SCOPE_IDENTITY() AS CandidateJobCollectionTxnID;      
 END TRY      
 BEGIN CATCH      
     IF @@TRANCOUNT > 0      
         ROLLBACK TRANSACTION;      
     EXEC uspErrorHandling;      
 END CATCH;      
SET NOCOUNT OFF;      
END

GO

