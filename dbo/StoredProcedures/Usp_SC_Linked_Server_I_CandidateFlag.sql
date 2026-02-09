
CREATE PROCEDURE Usp_SC_Linked_Server_I_CandidateFlag
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 21.01.2026
-- Description:	Candidate Program Status Entry Linked Server
-- =============================================
@Email AS VARCHAR(150) = '',
@CandidateProgramStatusMasterID AS INT = 0 
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
BEGIN TRANSACTION;

CREATE TABLE #CandidateIds (
	CandidateId INT PRIMARY KEY
);

INSERT INTO #CandidateIds (CandidateId)
	SELECT DISTINCT
		cm.CandidateID
	FROM CandidateMaster cm
	WHERE cm.Email = @Email;


DECLARE @IneligibleFlagID INT = (SELECT TOP 1
		CAST(KeyValue AS INT)
	FROM AppConfig
	WHERE KeyText = 'Rangamworks.Flag.Ineligible');

DECLARE @InReviewFlagID INT = (SELECT TOP 1
		CAST(KeyValue AS INT)
	FROM AppConfig
	WHERE KeyText = 'Rangamworks.Flag.InReview');

DECLARE @EligibleFlagID INT = (SELECT TOP 1
		CAST(KeyValue AS INT)
	FROM AppConfig
	WHERE KeyText = 'Rangamworks.Flag.Eligible');

DELETE CF
	FROM CandidateFlag CF
	JOIN #CandidateIds TC
		ON CF.CandidateID = TC.CandidateId
WHERE CF.FlagID IN (@IneligibleFlagID, @InReviewFlagID, @EligibleFlagID);


DECLARE @FlagID INT = 0;

IF (
	@CandidateProgramStatusMasterID = (SELECT TOP 1
			CAST(KeyValue AS INT)
		FROM AppConfig
		WHERE KeyText = 'CandidateProgramStatus.Ineligible')
	)
BEGIN
SET @FlagID = (SELECT TOP 1
		CAST(KeyValue AS INT)
	FROM AppConfig
	WHERE KeyText = 'Rangamworks.Flag.Ineligible');
  
  END;
ELSE
IF (
	@CandidateProgramStatusMasterID = (SELECT TOP 1
			CAST(KeyValue AS INT)
		FROM AppConfig
		WHERE KeyText = 'CandidateProgramStatus.InReview')
	)
BEGIN
SET @FlagID = (SELECT TOP 1
		CAST(KeyValue AS INT)
	FROM AppConfig
	WHERE KeyText = 'Rangamworks.Flag.InReview');
  
  END;
ELSE
IF (
	@CandidateProgramStatusMasterID = (SELECT TOP 1
			CAST(KeyValue AS INT)
		FROM AppConfig
		WHERE KeyText = 'CandidateProgramStatus.Eligible')
	)
BEGIN
SET @FlagID = (SELECT TOP 1
		CAST(KeyValue AS INT)
	FROM AppConfig
	WHERE KeyText = 'Rangamworks.Flag.Eligible');
  
  END;

INSERT INTO CandidateFlag (CandidateID,
FlagID,
CreatedDate)
	SELECT
		TC.CandidateId
	   ,@FlagID
	   ,GETDATE()
	FROM #CandidateIds TC;


DROP TABLE IF EXISTS #CandidateIds;


COMMIT TRANSACTION;
END TRY
BEGIN CATCH
IF @@TRANCOUNT > 0
ROLLBACK TRANSACTION;
EXEC uspErrorHandling;
END CATCH;
SET NOCOUNT OFF;
END

GO

