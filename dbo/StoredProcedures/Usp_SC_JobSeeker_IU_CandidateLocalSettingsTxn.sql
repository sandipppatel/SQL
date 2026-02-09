

CREATE PROCEDURE [Usp_SC_JobSeeker_IU_CandidateLocalSettingsTxn]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 18 NOV 2022
-- Description: Update the candidate Local Setting for Job seeker setting page
-- =============================================
@CandidateLocalSettingsTxnID INT=0
,@CandidateID INT=0
,@LanguageID INT=0
,@TimeZoneID INT=0
,@DateFormat VARCHAR(50)=NULL
,@TimeFormat VARCHAR(50)=NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		IF (@CandidateID>0)
			BEGIN
				DECLARE @CompanyID INT=1
				IF @LanguageID=0
					BEGIN
						SET @LanguageID=NULL
					END
				IF @TimeZoneID=0
					BEGIN
						SET @LanguageID=NULL
					END
				IF NOT EXISTS (SELECT 1 FROM CandidateLocalSettingsTxn CLST WITH(NOLOCK) WHERE CandidateID=@CandidateID)
					BEGIN
						INSERT INTO CandidateLocalSettingsTxn(CandidateID,LanguageID,TimeZoneID,DateFormat,TimeFormat,CompanyID)
						VALUES(@CandidateID,@LanguageID,@TimeZoneID,@DateFormat,@TimeFormat,@CompanyID)
					END
				ELSE
					BEGIN
						UPDATE CandidateLocalSettingsTxn 
							SET LanguageID=@LanguageID
								,TimeZoneID=@TimeZoneID
								,DateFormat=@DateFormat
								,TimeFormat=@TimeFormat
							WHERE CandidateID=@CandidateID
					END
			END
		SELECT @CandidateID
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

