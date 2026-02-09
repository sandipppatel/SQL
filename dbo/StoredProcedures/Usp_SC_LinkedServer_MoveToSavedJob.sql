    
CREATE PROCEDURE [Usp_SC_LinkedServer_MoveToSavedJob] @LinkId VARCHAR(36) = 0    
, @TalentChannelID INT = 0    
, @RequirementID INT = 0    
, @SaveOrUnSaveJob BIT = 0    
AS    
BEGIN    
 BEGIN TRY    
  SET NOCOUNT ON;    
    
 DECLARE @CandidateID INT = 0;    
 DECLARE @CompanyID AS INT = 1;    
    
 IF(@TalentChannelID>0)  
  BEGIN  
   SELECT    
   @CompanyID = CompanyID    
   FROM LinkedServerMaster    
   WHERE TalentChannelID = @TalentChannelID;    
  END  
 SELECT    
 @CandidateID = CandidateID    
 FROM TalentArbor.dbo.CandidateMaster WITH (NOLOCK)    
 WHERE LinkID = @LinkId    
 AND CompanyID = @CompanyID;    
    
  DECLARE @JobCollectionID INT=0    
  IF(@TalentChannelID=0)    
   BEGIN    
    SET @JobCollectionID=@RequirementID    
    SET @RequirementID=0    
   END    
        -- Normalize values    
        IF (@RequirementID = 0) SET @RequirementID = NULL;    
        IF (@JobCollectionID = 0) SET @JobCollectionID = NULL;    
    
        -- Determine which one to use    
        DECLARE @Exists INT;    
    
        IF (@SaveOrUnSaveJob = 1)    
        BEGIN    
            -- Check if record exists for either RequirementID or JobCollectionID    
            SELECT @Exists = COUNT(1)    
            FROM CandidateRequirementActivityTxn WITH (NOLOCK)    
            WHERE CandidateID = @CandidateID    
              AND ISNULL(RequirementID, 0) = ISNULL(@RequirementID, 0)    
              AND ISNULL(JobCollectionID, 0) = ISNULL(@JobCollectionID, 0)    
              AND JobActivityTypeID = 2;    
    
            IF (@Exists = 0)    
            BEGIN    
                INSERT INTO CandidateRequirementActivityTxn    
                (    
                    CandidateID,    
                    RequirementID,    
                    JobCollectionID,    
                    JobActivityTypeID,    
                    JobActivityDate,    
                    CompanyID    
                )    
                VALUES    
                (    
                    @CandidateID,    
                    @RequirementID,    
                    @JobCollectionID,    
                    2,    
                    GETDATE(),    
                    1    
                );    
    
                SELECT IDENT_CURRENT('CandidateRequirementActivityTxn') AS NewID;    
            END    
            ELSE    
            BEGIN    
                UPDATE CandidateRequirementActivityTxn    
                SET JobActivityTypeID = 2,    
                    JobActivityDate = GETDATE()    
                WHERE CandidateID = @CandidateID    
                  AND ISNULL(RequirementID, 0) = ISNULL(@RequirementID, 0)    
                  AND ISNULL(JobCollectionID, 0) = ISNULL(@JobCollectionID, 0)    
                  AND JobActivityTypeID = 2;    
    
                SELECT 1 AS Updated;    
            END    
        END    
        ELSE    
        BEGIN    
           IF NOT EXISTS(select 1 FROM CandidateRequirementActivityTxn WITH(NOLOCK)
				WHERE JobActivityTypeID = 5 AND ISNULL(RequirementID, 0) = ISNULL(@RequirementID, 0)              
              AND ISNULL(JobCollectionID, 0) = ISNULL(@JobCollectionID, 0))
			  BEGIN
					UPDATE CandidateRequirementActivityTxn              
					SET JobActivityTypeID = 5,              
						JobActivityDate = GETDATE()              
					WHERE CandidateID = @CandidateID              
					  AND ISNULL(RequirementID, 0) = ISNULL(@RequirementID, 0)              
					  AND ISNULL(JobCollectionID, 0) = ISNULL(@JobCollectionID, 0)              
					  AND JobActivityTypeID = 2;   
			  END 
			 ELSE 
				BEGIN
					UPDATE CandidateRequirementActivityTxn              
					SET JobActivityDate = GETDATE()              
					WHERE CandidateID = @CandidateID              
					  AND ISNULL(RequirementID, 0) = ISNULL(@RequirementID, 0)              
					  AND ISNULL(JobCollectionID, 0) = ISNULL(@JobCollectionID, 0)              
					  AND JobActivityTypeID = 5;   
						
						DELETE FROM CandidateRequirementActivityTxn 
						WHERE CandidateID = @CandidateID              
						AND ISNULL(RequirementID, 0) = ISNULL(@RequirementID, 0)              
						AND ISNULL(JobCollectionID, 0) = ISNULL(@JobCollectionID, 0)  
						AND JobActivityTypeID = 2;   
					   
				END
    
            SELECT 1 AS UnSaved;    
        END    
    END TRY      
    BEGIN CATCH      
        EXEC uspErrorHandling;      
    END CATCH;      
END;

GO

