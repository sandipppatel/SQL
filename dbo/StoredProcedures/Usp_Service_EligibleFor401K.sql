

CREATE PROCEDURE [dbo].[Usp_Service_EligibleFor401K]
/*
Author		:	Haresh
Created ON.	:	20/08/2015
Description :	Summery Report of Eligible for 401K(Employment)............
Parameter	:	exec [Usp_Service_EligibleFor401K]
*/
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

		--IF DATEPART(HOUR, GETDATE()) = 8
		--	AND (
		--		DATEPART(minute, GETDATE()) >= 15
		--		AND DATEPART(minute, GETDATE()) <= 30
		--		)
		--	AND ((datepart(dw, GETDATE()) + @@DATEFIRST - 2) % 7 + 1) != 6
		--	AND ((datepart(dw, GETDATE()) + @@DATEFIRST - 2) % 7 + 1) != 7
		--BEGIN
		--	IF NOT EXISTS (
		--			SELECT *
		--			FROM ScheduleEmail
		--			WHERE ScheduleType = 'Daily'
		--				AND ScheduleFor = 'EligibleFor401K'
		--				AND DATEDIFF(DAY, ScheduleDate, GETDATE()) = 0
		--			)
		--	BEGIN
				SELECT Etxn.EmploymentOATXNID
					,Emp.EmploymentID
					,S.SelectionID
					,S.RequirementID
					,S.CandidateID
					,RM.RequirementCode
					,client.ClientName
					,JTM.JobTitleText
					,ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.Email)AS CandidateName
					,Emp.EmploymentStartDate
					,a.EmploymentExpectedEndDate AS 'EmploymentEndDate'
					,isnull(AMuser.UserID, 0) AS AMuserID
				FROM Selection S WITH(NOLOCK)
				INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
				INNER JOIN RequirementMaster RM WITH(NOLOCK)  ON RM.RequirementID = S.RequirementID
				INNER JOIN CandidateMaster CM WITH(NOLOCK)  ON CM.CandidateID = S.CandidateID
				INNER JOIN ClientMaster client WITH(NOLOCK)  ON client.ClientID = RM.ClientID
				INNER JOIN JobTitleMaster JTM WITH(NOLOCK)  ON JTM.JobTitleID = RM.JobTitleID
				LEFT OUTER JOIN RequirementUserTxn RU WITH(NOLOCK)  ON RU.RequirementID = RM.RequirementID
				LEFT OUTER JOIN UserMaster RCuser WITH(NOLOCK)  ON RCuser.UserID = RU.ResourceCoordinator
				LEFT OUTER JOIN UserMaster AMuser WITH(NOLOCK)  ON AMuser.UserID = RU.AccountManager
				INNER JOIN OfferAcceptedTXN Otxn WITH(NOLOCK)  ON Otxn.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN EmploymentOfferAcceptedTXN Etxn WITH(NOLOCK)  ON Etxn.OfferAcceptedTXNID = Otxn.OfferAcceptedTXNID
				INNER JOIN Employment Emp WITH(NOLOCK)  ON Emp.EmploymentOATXNID = Etxn.EmploymentOATXNID
				INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK)  ON OAM.OfferAcceptedID = Otxn.OfferAcceptedID
				INNER JOIN HiringBackgroundAndDrugCheck HBDC WITH(NOLOCK)  ON HBDC.OfferAcceptedID = OAM.OfferAcceptedID
				LEFT OUTER JOIN (
					SELECT EmploymentOATXNID,EmploymentExpectedEndDate,
					RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc) destrank
					FROM EmploymentEnd 				
					) a ON a.EmploymentOATXNID = Etxn.EmploymentOATXNID	AND destrank=1		
				WHERE 
					MS.ActionTaken = 7
					AND OAM.HiringStatusID = 2
					AND DATEDIFF(Day, Emp.EmploymentStartDate,GetDate())=365
					AND RM.ClientID<>110
		--	END
			
		--END
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

