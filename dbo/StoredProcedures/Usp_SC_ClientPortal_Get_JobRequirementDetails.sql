
CREATE PROCEDURE [Usp_SC_ClientPortal_Get_JobRequirementDetails]
-- =============================================
-- Author:		Scuhit Khunt
-- Create date:	16-10-2023
-- Description:	Get Job Requirements [Replica: Usp_SC_JobSeeker_Get_JobRequirementDetails]
-- EXEC Usp_SC_ClientPortal_Get_JobRequirementDetails @RequirementID =3648, @ClientID=3403, @CandidateID =0  
-- =============================================
-- Add the parameters for the stored procedure here
@RequirementID INT = 0
, @ClientID INT = 0
, @CandidateID INT = 0
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY

		DECLARE @IsJobSaved BIT = 0
		IF EXISTS (SELECT
					1
				FROM CandidateRequirementActivityTxn WITH (NOLOCK)
				WHERE RequirementID = @RequirementID
				AND JobActivityTypeID = 2
				AND CandidateID = @CandidateID)

			SET @IsJobSaved = 1

		ELSE

			SET @IsJobSaved = 0


		SELECT
			rm.RequirementID
		   ,rm.PositionsOpened
		   ,rm.Slots
		   ,rm.CreatedDate
		   ,(SELECT
					RequirementCode_Display
				FROM UDF_SC_GetRangamJobReqNo(@ClientID, @RequirementID))
			RequirementCode
		   ,rm.RequirementOpenDate
		   ,rm.RequirementCloseTentativeDate
		   ,rm.DueDate
		   ,DATEDIFF(DAY, rm.CreatedDate, GETDATE()) AS NoOfDays
		   ,rm.RequirementDuration
		   ,rm.RequirementJobDescription
		   ,CONVERT(VARCHAR, rm.CreatedDate, 107) AS CreatedDate
		   ,LTRIM(RIGHT(CONVERT(VARCHAR(20), rm.CreatedDate, 100), 7)) Createdtime
		   ,CreatedBy = CreateUser.DisplayUserName
		   ,ModifiedBy = ModifiedUser.DisplayUserName
		   ,CONVERT(VARCHAR, rm.ModifiedDate, 107) AS ModifiedDate
		   ,LTRIM(RIGHT(CONVERT(VARCHAR(20), rm.ModifiedDate, 100), 7)) Modifiedtime
		   ,JT.JobTitleText
			--,ISNULL(AM.Address1,vw_Add.BaseAddress) as Location	
		   ,Location = COALESCE(CITYM.CityName + ', ', '') + COALESCE(STM.StateShortName + ' ', '') + ISNULL(ZM.zipcode, '')
		   ,JTM.JobTypeText
		   ,'SourcePros' Source
		   ,RR.BillRateFromClient
		   ,RR.PayRateToCandidate
		   ,PRT.PayRateTypeText
		   ,LAI = CONVERT(INT, RI.TAI)
		   ,PAI = CONVERT(INT, RI.AAI)
		   ,Experience
		   ,ROT.Description RemoteOptionType
		   ,SM.StatusName
		   ,ZM.zipcode
		   ,CITYM.CityName
		   ,STM.StateName
		   ,STM.StateShortName
		   ,rm.ClientID
		   ,CM.ClientName
		   ,RQS.Skills
		   ,vw_Add.CountryShortName
		   ,vw_Add.BaseAddress
		   ,DM.DepartmentName
		   ,(SELECT
					S.SelectionDate
				FROM selection S
				WHERE S.Candidateid = @CandidateID
				AND S.RequirementID = @RequirementID)
			AS AppliedDate
		   ,CASE
				WHEN A.actionId IN (5) THEN 'Interview'
				WHEN A.actionId IN (8) THEN 'Not Selected'
				WHEN A.actionId IN (1, 2) THEN 'Applied'
				WHEN A.actionId IN (6, 7) THEN 'Hired'
				WHEN A.actionId IN (3, 4) THEN 'In Review'
				ELSE 'NA'
			END ApplicationStatus
		   ,COALESCE((SELECT TOP 1
					JobActivityDate
				FROM CandidateRequirementActivityTxn WITH (NOLOCK)
				WHERE RequirementID = @RequirementID
				AND JobActivityTypeID = 4
				AND CandidateID = @CandidateID)
			, NULL) LastViewdDate
		   ,S.SelectionID
		   ,@IsJobSaved AS IsJobSaved
		   ,CU.Code PayRateToCandidateCurrencyCode
		   ,COALESCE(CT.CandidateRequirementActivityTxnID, 0) AS CandidateRequirementActivityTxnID
		   ,TalentChannelId = 2
		   ,CTM.CategoryName
		   ,RemoteOptionTypeName=(CASE
				WHEN ROT.DisplayText = 'Yes' THEN 'Remote'
				WHEN ROT.DisplayText = 'Possible' THEN 'Possibly remote'
				WHEN ROT.DisplayText = 'Temporary' THEN 'Temporarily remote'
				WHEN ROT.DisplayText = 'Partial' THEN 'Partially remote'
				ELSE ''
			END) 
		FROM RequirementMaster rm WITH (NOLOCK)
		LEFT JOIN Selection S WITH (NOLOCK)
			ON rm.RequirementID = S.RequirementID
				AND S.CandidateID = @CandidateID
		LEFT JOIN CandidateRequirementActivityTxn CT WITH (NOLOCK)
			ON CT.RequirementID = rm.RequirementID
				AND CT.CandidateID = @CandidateID
				AND CT.JobActivityTypeID = 2
		LEFT JOIN SingleSelection ss WITH (NOLOCK)
			ON ss.SelectionID = S.SelectionID
		LEFT JOIN ActionMaster A WITH (NOLOCK)
			ON A.ActionID = ss.ActionID
		LEFT JOIN JobTitleMaster JT WITH (NOLOCK)
			ON JT.JobTitleID = rm.JobTitleID
		LEFT JOIN DepartmentMaster DM WITH (NOLOCK)
			ON DM.DepartmentID = rm.DepartmentID
		LEFT JOIN RequirementSkill RQS WITH (NOLOCK)
			ON RQS.RequirementID = rm.RequirementID
		LEFT JOIN RequirementLocation RL WITH (NOLOCK)
			ON RL.RequirementID = rm.RequirementID
		LEFT JOIN AddressMaster AM WITH (NOLOCK)
			ON RL.AddressID = AM.AddressID
		LEFT JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)
			ON vw_Add.AddressID = AM.AddressID
		LEFT OUTER JOIN ZIPCodeMaster AS ZM
			ON AM.ZIPCodeID = ZM.ZIPCodeID
		LEFT OUTER JOIN dbo.CityMaster AS CITYM
			ON CITYM.CityID = ZM.CityID
		LEFT OUTER JOIN dbo.StateMaster AS STM
			ON STM.StateID = CITYM.StateID
		LEFT JOIN JobTypeMaster JTM WITH (NOLOCK)
			ON JTM.JobTypeID = rm.JobTypeID
		LEFT JOIN RequirementRate RR WITH (NOLOCK)
			ON RR.RequirementID = rm.RequirementID
		LEFT JOIN CurrencyMaster CU WITH (NOLOCK)
			ON CU.CurrencyID = RR.PayRateToCandidateCurrencyID
		LEFT JOIN PayRateTypeMaster PRT WITH (NOLOCK)
			ON PRT.PayRateTypeID = RR.PayRateTypeID
		LEFT JOIN RemoteOptionTypeMaster ROT WITH (NOLOCK)
			ON ROT.RemoteOptionTypeID = rm.RemoteOptionTypeID
		LEFT JOIN RequirementIndicator RI WITH (NOLOCK)
			ON RI.RequirementID = rm.RequirementID
		LEFT JOIN RequirementStatusTxn RS WITH (NOLOCK)
			ON RS.RequirementID = rm.RequirementID
		LEFT JOIN StatusMaster SM WITH (NOLOCK)
			ON SM.StatusID = RS.StatusID
		LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK)
			ON CM.ClientID = rm.ClientID
		LEFT OUTER JOIN CategoryMaster CTM WITH (NOLOCK) 
			ON CTM.CategoryID = RM.CategoryID
		LEFT JOIN UserMaster CreateUser WITH (NOLOCK)
			ON CreateUser.UserID = rm.CreatedBy
		LEFT JOIN UserMaster ModifiedUser WITH (NOLOCK)
			ON ModifiedUser.UserID = rm.ModifiedBy
		WHERE rm.RequirementID = @RequirementID
		AND rm.ClientID = @ClientID

		EXEC Usp_SC_Get_JobRequirementShifts @RequirementID

		SELECT
			rm.RequirementID
		   ,RCU.FileDocument
		   ,RCU.FileType
		   ,RCU.FileExtension
		   ,RCU.FileName
		FROM RequirementMaster rm WITH (NOLOCK)
		INNER JOIN RequirementUpdateClient RCU WITH (NOLOCK)
			ON RCU.RequirementID = rm.RequirementID
		WHERE rm.RequirementID = @RequirementID
		AND rm.ClientID = @ClientID
		AND RCU.FileDocument IS NOT NULL

		SELECT
			rm.RequirementID
		   ,RD.FileName
		   ,RD.FileType
		   ,RD.FileExtension
		FROM RequirementMaster rm WITH (NOLOCK)
		INNER JOIN RequirementDocument RD WITH (NOLOCK)
			ON RD.RequirementID = rm.RequirementID
		WHERE rm.RequirementID = @RequirementID
		AND rm.ClientID = @ClientID

		SELECT
			COALESCE(COUNT(CASE
				WHEN SS.ActionID = 3 AND
					SM.SubmissionStatus = 2 THEN SS.ActionID
			END), 0) AS 'Submission'
		   ,COALESCE(COUNT(CASE
				WHEN SS.ActionID = 3 AND
					SM.SubmissionStatus = 1 THEN SS.ActionID
			END), 0) AS 'ReadyToSubmit'
		   ,COALESCE(COUNT(CASE SS.ActionID
				WHEN 4 THEN SS.ActionID
			END), 0) AS 'Shortlisted'
		   ,COALESCE(COUNT(CASE SS.ActionID
				WHEN 5 THEN SS.ActionID
			END), 0) AS 'Interview'
		   ,COALESCE(COUNT(CASE SS.ActionID
				WHEN 6 THEN SS.ActionID
			END), 0) AS 'Offered'
		   ,COALESCE(COUNT(CASE SS.ActionID
				WHEN 7 THEN SS.ActionID
			END), 0) AS 'Accepted'
		   ,COALESCE(COUNT(CASE SS.ActionID
				WHEN 9 THEN SS.ActionID
			END), 0) AS 'Rejected'
		   ,PotentialMatches = ISNULL((SELECT
					COUNT(CD.CandidateID)
				FROM ResumeMatch RSM WITH (NOLOCK)
				INNER JOIN CandidateMaster CD WITH (NOLOCK)
					ON RSM.CandidateID = CD.CandidateID
				WHERE RSM.RequirementID = @RequirementID)
			, 0)
		   ,QualifiedSubmissions = ISNULL((SELECT
					SUM(TotalSubmission)
				FROM vw_SC_TotalSubmission TSubmission WITH (NOLOCK)
				WHERE TSubmission.RequirementID = @RequirementID)
			, 0)
		FROM requirementMAster RM WITH (NOLOCK)
		LEFT JOIN Selection S WITH (NOLOCK)
			ON RM.RequirementID = S.RequirementID
		LEFT JOIN SingleSelection SS WITH (NOLOCK)
			ON SS.SelectionID = S.SelectionID
		LEFT JOIN MultipleSelection MSub WITH (NOLOCK)
			ON MSub.SelectionID = SS.SelectionID
				AND MSub.ActionTaken = 3
		LEFT JOIN SubmissionTXN sTxn WITH (NOLOCK)
			ON sTxn.MultipleSelectionID = MSub.MultipleSelectionID
		LEFT JOIN SubmissionMaster SM WITH (NOLOCK)
			ON SM.SubmissionID = sTxn.SubmissionID
		WHERE RM.RequirementID = @RequirementID
		AND RM.ClientID = @ClientID
		GROUP BY RM.RequirementID

	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

