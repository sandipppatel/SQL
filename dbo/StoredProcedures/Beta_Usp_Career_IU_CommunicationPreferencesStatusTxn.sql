CREATE PROCEDURE [Beta_Usp_Career_IU_CommunicationPreferencesStatusTxn] 
-- =============================================  
-- Author      : [Srishti Gaur]  
-- Create date : [04/06/2024]  
-- Description : Insert or Update Communication Preferences Status  
-- =============================================  
    @CandidateID INT = 0,  
    @Flags VARCHAR(500) = NULL,  
    @Comment VARCHAR(500) = NULL,  
    @CompanyID INT = NULL,  
    @CreatedOrModifiedBy INT = 0,
    @flaggedbycandidate BIT = NULL
AS  
BEGIN  
    BEGIN TRY  
        SET NOCOUNT ON;    
  
        DECLARE @tblFlagType TABLE(rowId INT, FlagID INT);  
  
        INSERT INTO @tblFlagType  
        SELECT * FROM DelimitedSplit8K(@Flags, ',');  
  
        DELETE FROM @tblFlagType  
        WHERE FlagID = 0 OR FlagID IS NULL;  
  
        DELETE FROM CandidateFlag WHERE CandidateID = @CandidateID  
        AND FlagID <> 12  
        AND FlagID NOT IN (SELECT FlagID FROM @tblFlagType);  
  
        INSERT INTO CandidateFlag(CandidateID, FlagID, Comment, CompanyID, UserId)  
        SELECT @CandidateID, FlagID, ISNULL(@Comment, NULL), @CompanyID,  
			CASE WHEN @CreatedOrModifiedBy = 0 THEN 55 ELSE @CreatedOrModifiedBy END  
        FROM @tblFlagType  
        WHERE FlagID NOT IN (SELECT FlagID FROM CandidateFlag WITH (NOLOCK) WHERE CandidateID = @CandidateID);  
  
		IF @flaggedbycandidate = 1
		BEGIN
			INSERT INTO CandidateSelfFlagged(CandidateID ,FlagID,	CreatedDate)
			SELECT @CandidateID, FlagID,  getdate() FROM @tblFlagType  
        END


        UPDATE CandidateFlag  
        SET Comment = @Comment
        WHERE CandidateID = @CandidateID AND FlagID in (select FlagID FROM @tblFlagType )
  
        SELECT 1 AS Result;  
    END TRY  
    BEGIN CATCH  
        -- Handle errors here  
        EXEC dbo.uspErrorHandling;  
        SELECT 0 AS Result;  
    END CATCH;  
END;

GO

