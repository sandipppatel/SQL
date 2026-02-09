CREATE PROCEDURE  Usp_SC_I_CandidateJobCollectionStatus    
-- =============================================    
-- Author:  Suchit Khunt    
-- Create date: 13-11-2025    
-- Description: Get dropdown data for direct job status master     
/*     
EXEC Usp_SC_I_CandidateJobCollectionStatus     
@CandidateJobCollectionTxnID = 3,@DirectJobStatusMasterID =2,@UserID = 2781     
*/    
-- =============================================    
(    
    @CandidateJobCollectionTxnID          INT,    
    @DirectJobStatusMasterID              INT,            
    @UserID                            INT,    
 @StatusDate DateTime  
)    
AS    
    
BEGIN    
SET NOCOUNT ON;    
 BEGIN TRY    
    
 DECLARE @ReturnID AS INT = 0;    
    
 -------------------------------------------------------    
    -- 1. Check if record exists    
    -------------------------------------------------------    
    SELECT @ReturnID = CandidateJobCollectionStatusTxnID    
    FROM CandidateJobCollectionStatusTxn    
    WHERE CandidateJobCollectionTxnID = @CandidateJobCollectionTxnID    
      AND DirectJobStatusMasterID     = @DirectJobStatusMasterID;    
    
     
    -------------------------------------------------------    
    -- 2. If exists → Update Modified fields & return PK    
    -------------------------------------------------------    
    IF (@ReturnID IS NOT NULL AND @ReturnID > 0)    
    BEGIN    
     
        UPDATE CandidateJobCollectionStatusTxn    
        SET     
            ModifiedDate = GETDATE(),    
            ModifedBy    = @UserID    
        WHERE CandidateJobCollectionStatusTxnID = @ReturnID;    
    
        SELECT @ReturnID;    
    
  RETURN;    
    END    
    
       
    
  BEGIN TRANSACTION;    
   -------------------------------------------------------    
    -- 3. If not exists → Insert new record    
    -------------------------------------------------------    
      
    INSERT INTO CandidateJobCollectionStatusTxn    
    (    
        CandidateJobCollectionTxnID,    
        DirectJobStatusMasterID,    
        StatusDate,    
        IsActive,    
        CreatedDate,    
        CreatedBy,     
        LinkID   
    )    
    VALUES    
    (    
        @CandidateJobCollectionTxnID,    
        @DirectJobStatusMasterID,    
        @StatusDate,    
        1,    
        GETDATE(),    
        @UserID,     
        NEWID()   
    );    
    
       
  COMMIT TRANSACTION;    
      
   -------------------------------------------------------    
    -- 4. Return new ID    
    -------------------------------------------------------    
    SET @ReturnID = SCOPE_IDENTITY();    
      
  SELECT @ReturnID;    
 END TRY    
 BEGIN CATCH    
     IF @@TRANCOUNT > 0    
         ROLLBACK TRANSACTION;    
     EXEC uspErrorHandling;    
 END CATCH;    
SET NOCOUNT OFF;    
END

GO

