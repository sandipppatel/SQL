CREATE PROCEDURE [USP_SC_MoveToSavedJob]   
-- =============================================  
/*  
Author        : Vishakha Thorave  
Modified by   : ChatGPT  
Modified date : 04-Nov-2025  
Description   : Move to saved job — supports RequirementID or JobCollectionID  
Parameters    : EXEC [USP_SC_MoveToSavedJob] 48445, 1254495, 0, 1, 0  
Update History
#		Date			Auther		Desc
1		5-Nov-2025		Haresh		— supports RequirementID or JobCollectionID  

*/  
-- =============================================  
@TalentChannelID    INT = 0,  
@RequirementID      INT = 0,  
@CandidateID        INT = 0,  
@SaveOrUnSaveJob    BIT 
AS  
BEGIN  
    BEGIN TRY  
        SET NOCOUNT ON;  

		DECLARE @JobCollectionID INT=0
		if(@TalentChannelID=0)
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
            UPDATE CandidateRequirementActivityTxn
            SET JobActivityTypeID = 5,
                JobActivityDate = GETDATE()
            WHERE CandidateID = @CandidateID
              AND ISNULL(RequirementID, 0) = ISNULL(@RequirementID, 0)
              AND ISNULL(JobCollectionID, 0) = ISNULL(@JobCollectionID, 0)
              AND JobActivityTypeID = 2;

            SELECT 1 AS UnSaved;
        END
    END TRY  
    BEGIN CATCH  
        EXEC uspErrorHandling;  
    END CATCH;  
END;

GO

