CREATE PROCEDURE [Beta_usp_I_BulkSMS] 
/*
	Author:	Shailesh Desai
	Created date:	23 FEB 2024
	Description:	Insert Bulk SMS from Matches.

*/
@SMSID INT = 0
,@SMSStatus INT = 0
,@SentDateTime DATETIME = NULL
,@SMSBody VARCHAR(350) = ''
,@SMSNumber VARCHAR(15) = ''
,@CandidateIDs Varchar(250) = ''
,@RequirementID INT = 0
,@UserID INT = 0
,@ActionID INT = 0
,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY		
		SET NOCOUNT ON
			Declare @CountryCode INT = 1, @IsMarketingSMSDone  bit = 0;
			DECLARE @Number Varchar(15)
			SET @Number = CASE WHEN LEN(@SMSNumber) = 11 THEN SUBSTRING(@SMSNumber,2,11) ELSE @SMSNumber END

			IF OBJECT_ID('tempdb..#TempCandidate') IS NOT NULL
                 BEGIN
                     DROP TABLE #TempCandidate;
                 END;
             CREATE TABLE #TempCandidate
             (rowId           INT IDENTITY,
              CandidateID     INT,
			  Number         VARCHAR(15)      
             );

			INSERT INTO #TempCandidate
             (
				CandidateID,
				Number
             )
             SELECT cm.CandidateID,
					ISNULL(CM.Mobile,ISNULL(CM.Home,CM.Work))
              FROM CandidateMaster cm
                    INNER JOIN dbo.Split(@CandidateIDs, ',') s ON s.data = cm.CandidateID
                    INNER JOIN dbo.DelimitedSplit8K(@CandidateIDs, ',') cid ON cid.Item = cm.CandidateID
			OPTION(MAXRECURSION 0);
		
			INSERT INTO [SMSMaster] (SMSBody
				,SMSNumber
				,SMSDateTime
				,SMSStatus
				,IsSMSReceiveOrSend
				,CandidateID
				,RequirementID
				,UserID
				,ActionID
				,CompanyID)
			SELECT @SMSBody
					,CONCAT(@CountryCode,Replace(Number,'-',''))
					,GETDATE()
					,@SMSStatus
					,1
					,CandidateID
					,@RequirementID
					,@UserID
					,@ActionID
					,@CompanyID
			FROM #TempCandidate	
		
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

