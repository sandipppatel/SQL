CREATE PROCEDURE [Beta_usp_Get_CallConfirm]
-- =============================================
-- Author: HARESH KYADA
-- Create date	: 25-OCT-2018
-- Description	: Get Call Confirm Details
--Parameters	: Exec [Beta_usp_Get_CallConfirm] @CompanyID=1,@SelectionID=10956510
--Revised By Kunal Adhikari on 28 June 2023- Added variables  @miles and @transportation and related code 
-- =============================================
--Update History :-
----------------------------------------------------------------------------------------------------
--SrNo.                        UpdatedDate                    UpdatedBy                     Description
--1.                           14-Feb-2024					  Kruti Tur                     Added IsHelpful feedback - 10219
----------------------------------------------------------------------------------------------------
-- DECLARE
 @CompanyID TINYINT=1,
 @SelectionID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @miles DECIMAL(8,2),@transportation INT 
		SELECT top 1
		   @miles=(SELECT CASE WHEN rad.Longitude IS NOT NULL THEN 
					 Round((GEOGRAPHY::Point(isnull(rad.Latitude,0), isnull(rad.Longitude,0), 4326)
					.STDistance(GEOGRAPHY::Point(ISNULL(CM.Latitude,0),ISNULL(CM.Longitude,0), 4326)))/ 1609.344,2) 
					ELSE 
						0
					END)
				FROM Selection S WITH (NOLOCK) INNER JOIN Beta_vw_Candidate_All_Detail CM WITH(NOLOCK)
				ON cm.CandidateID=S.CandidateID
				INNER JOIN RequirementMaster RM WITH(NOLOCK)
				ON RM.RequirementID=S.RequirementID
				LEFT JOIN RequirementLocation RL WITH(NOLOCK)
					ON RL.RequirementID=RM.RequirementID
				LEFT JOIN Beta_vw_AddressDetail RAD WITH(NOLOCK)
					ON RAD.AddressID=RL.AddressID
				WHERE s.selectionid=@SelectionID
					AND s.companyID=@CompanyID

SET @transportation= ltrim(rtrim(str(@miles)))
--SELECT @miles SELECT @transportation

		--SELECT 
		SELECT top 1  
		CM.CandidateID
		,CM.Email
		,cm.CandidateName
		,cm.Home
		,cm.Work
		,cm.Mobile
		,CM.OtherPhoneNumber
		,CM.PortalNameID
		,cm.PortalNameText
		,cm.VisaName
		,cm.MinSalary
		,cm.MaxSalary
		,cm.PayRateTypeText
		,cm.ProfileUpdated
		,cm.Relocation
		,cm.MainAddress
		,cm.ZIPCode
		,flags.DNC
		,RM.RequirementCode	
		--,CASE WHEN rad.Longitude IS NOT NULL THEN 
		--	 Round((GEOGRAPHY::Point(isnull(rad.Latitude,0), isnull(rad.Longitude,0), 4326)
		--	.STDistance(GEOGRAPHY::Point(ISNULL(CM.Latitude,0),ISNULL(CM.Longitude,0), 4326)))/ 1609.344,2) 
		--	ELSE 
		--		0
		--	END
		--AS Miles
		,@miles AS Miles
		,S.SelectionID
		,S.RequirementID
		,scd.SubmissionConfirmedDetailID
		,scd.JoiningTimeText
		,scd.IsConfirmationReceived
		,scd.ConfRcvDetail
		,scd.IsReferenceReceived
		,scd.RefRcvDetail
		,scd.Nationality
		,scd.IsCrimeAdmitted
		,scd.CrimeDetail
		,scd.ReasonForChange
		,scd.IsSubmittedIn3MonthsForClient
		,scd.SubmissionDetail
		,scd.IsGraduate
		,scd.EducationDetail
		,scd.CanProvideEducationProof
		,scd.AnyOtherInterviewOrJobOffer

		--,Transportation=CASE WHEN scd.SelectionID IS NULL THEN 
		--	CASE WHEN rad.Longitude IS NOT NULL THEN 
		--		 ltrim(rtrim(str(Round((GEOGRAPHY::Point(isnull(rad.Latitude,0), isnull(rad.Longitude,0), 4326)
		--		.STDistance(GEOGRAPHY::Point(ISNULL(CM.Latitude,0),ISNULL(CM.Longitude,0), 4326)))/ 1609.344,2) )))
		--		ELSE 
		--			''
		--		END
		--ELSE 
		--	 scd.Transportation
		--END
		,Transportation=@transportation
		--,scd.Transportation
		,scd.DeviceConfirmation
		,scd.DressCode
		,scd.ManufacturingEnvironment
		,scd.Attendance
		,scd.Keypoints
		,SMST.BillRateFromClient AS 'SubmissionBillRate'
		,SMST.PayRateToCandidate AS 'SubmissionPayRate'
		,SMST.PayRateTypeID AS 'SubmissionPRType'
		,SMSC.SubmissionComment
		,clm.IsSubmissionConfirmationRequired	
		,ISNULL(CRFtxn.IsFeedbackHelpful,0) AS IsFeedbackHelpful
	FROM Selection S WITH(NOLOCK)
	INNER JOIN Beta_vw_Candidate_All_Detail CM WITH(NOLOCK)
		ON cm.CandidateID=S.CandidateID
	LEFT JOIN Beta_vw_Candidate_Flags flags 
		ON flags.CandidateID=cm.CandidateID
	INNER JOIN RequirementMaster RM WITH(NOLOCK)
		ON RM.RequirementID=S.RequirementID
	LEFT JOIN RequirementLocation RL WITH(NOLOCK)
		ON RL.RequirementID=RM.RequirementID
	LEFT JOIN Beta_vw_AddressDetail RAD WITH(NOLOCK)
		ON RAD.AddressID=RL.AddressID
	LEFT OUTER JOIN ClientMaster clm WITH(NOLOCK) 
		ON rm.ClientID=clm.ClientID
	LEFT JOIN SubmissionConfirmedDetail scd
		ON scd.SelectionID=S.SelectionID
	LEFT JOIN MultipleSelection ms 
		ON ms.SelectionID=scd.SelectionID AND ActionTaken=3
	LEFT JOIN SubmissionTXN STXN WITH (NOLOCK) 
		ON STXN.MultipleSelectionID = MS.MultipleSelectionID
	LEFT JOIN SubmissionMaster SMST WITH (NOLOCK) 
		ON SMST.SubmissionID = STXN.SubmissionID
	LEFT JOIN SubmissionComment SMSC WITH (NOLOCK) 
		ON SMST.SubmissionID = SMSC.SubmissionID
	LEFT OUTER JOIN CandidateResumeFeedbackHelpfulTxn CRFtxn WITH(NOLOCK)  
						ON CRFtxn.CandidateID = S.CandidateID
			
	WHERE S.SelectionID=@SelectionID
		AND S.CompanyID=@CompanyID
	
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

