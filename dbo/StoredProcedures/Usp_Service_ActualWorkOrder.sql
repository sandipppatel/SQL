
CREATE PROCEDURE  [Usp_Service_ActualWorkOrder]
/*
Author		: Sandip Patel
Updated On	: 19/08/2015
Description	: 1st NOV - Exclude Talon and Viaquest candidate from the notification
Parameters	: Exec [usp_ActualWorkOrder]
*/
AS
BEGIN
	BEGIN TRY
		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

		--IF DATEPART(HOUR, GETDATE()) = 7 --chage 7:AM every Monday
		--	AND (
		--		DATEPART(minute, GETDATE()) >= 15 -- chnage 15 minute 
		--		AND DATEPART(minute, GETDATE()) <= 30 -- to 30 minute
		--		)
		--	AND ((datepart(dw, GETDATE()) + @@DATEFIRST - 2) % 7 + 1) = 1 -- Change weekday when you want
		--BEGIN
		--	IF NOT EXISTS (
		--			SELECT *
		--			FROM ScheduleEmail WITH(NOLOCK)
		--			WHERE ScheduleType = 'Weekly'
		--				AND ScheduleFor = 'ActualWorkOrder'
		--				AND DATEDIFF(DAY, ScheduleDate, GETDATE()) = 0
		--			)
		--	BEGIN
				 SELECT RM.RequirementCode
					,client.ClientName 
					,JTM.JobTitleText 
					,CM.FirstName + ' ' + ISNULL(CM.LastName, '') AS 'CandidateName'
					,CM.Email AS 'Email'
					,emp.EmploymentStartDate 'OfferStartDate'
					,a.EmploymentExpectedEndDate AS 'OfferEndDate'
					,AWO.ActualWorkOrderID
					,a.EmploymentOATXNID
					,OAM.OfferAcceptedID
					,RM.RequirementID
					,isnull(AMuser.UserID, 0) AS AMuserID
					,isnull(RCuser.UserID, 0) AS RCuserID
				INTO #tbl
				FROM Selection S WITH(NOLOCK)
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
				INNER JOIN ClientMaster client WITH(NOLOCK)  ON client.ClientID = RM.ClientID
				INNER JOIN JobTitleMaster JTM WITH(NOLOCK)  ON JTM.JobTitleID = RM.JobTitleID
				LEFT OUTER JOIN RequirementUserTxn RU WITH(NOLOCK)  ON RU.RequirementID = RM.RequirementID
				LEFT OUTER JOIN UserMaster RCuser WITH(NOLOCK)  ON RCuser.UserID = RU.ResourceCoordinator
				LEFT OUTER JOIN UserMaster AMuser WITH(NOLOCK)  ON AMuser.UserID = RU.AccountManager
				INNER JOIN CandidateMaster CM WITH(NOLOCK)  ON CM.CandidateID = S.CandidateID
				left join CandidatePortal CP WITH(NOLOCK) ON CP.CandidateID = CM.CandidateID
				INNER JOIN SingleSelection SS WITH(NOLOCK)  ON SS.SelectionID = S.SelectionID
				INNER JOIN MultipleSelection Ms WITH(NOLOCK)  ON Ms.SelectionID = S.SelectionID
				INNER JOIN OfferAcceptedTXN oxTxn WITH(NOLOCK)  ON oxTxn.MultipleSelectionID = Ms.MultipleSelectionID
				INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK)  ON OAM.OfferAcceptedID = oxTxn.OfferAcceptedID
				LEFT OUTER JOIN EmploymentOfferAcceptedTXN eoTxn WITH(NOLOCK)  ON eoTxn.OfferAcceptedTXNID = oxTxn.OfferAcceptedTXNID
				LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)  ON EPSD.EmploymentOATXNID = eoTxn.EmploymentOATXNID
				LEFT OUTER JOIN Employment emp WITH(NOLOCK)  ON emp.EmploymentOATXNID = eoTxn.EmploymentOATXNID
				LEFT OUTER JOIN HiringBackgroundAndDrugCheck HBDC WITH(NOLOCK)  ON HBDC.OfferAcceptedID = OAM.OfferAcceptedID
				LEFT OUTER JOIN ActualWorkOrder AWO WITH(NOLOCK)  ON AWO.BackgroundAndDrugcheckID = HBDC.BackgroundAndDrugCheckID
				LEFT OUTER JOIN (
					SELECT EmploymentOATXNID,EmploymentExpectedEndDate,
						RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
						FROM EmploymentEnd
					) a ON a.EmploymentOATXNID = eoTxn.EmploymentOATXNID AND destrank=1
				WHERE RM.ClientID NOT IN(207,110)-- 'turn off for client ViaQuest
				 AND client.ClientAccountTypeID = 1 AND SS.ActionID = 7
					AND Ms.ActionTaken = 7
					AND CP.PortalNameID NOT IN (11,12,17) ------  NOT FOR VETERANCE CANDIDATE ( 11 = RCI Veteran, 12 = SourceVets (ViaQuest), 17 = ViaQuest(Payroll))
					AND OAM.HiringStatusID IN (
						1
						,2
						)
					AND EPSD.EmploymentProjectStatusMasterID IN (1,10,11)
					--AND OAM.OfferAcceptedStartDate >= CONVERT(DATETIME, DATEADD(month, - 6, GETDATE())) --minus 6 month
					--AND OAM.OfferAcceptedStartDate >= CONVERT(DATETIME, DATEADD(month, - 1, GETDATE()))
					and DATEDIFF(Day, OAM.OfferAcceptedStartDate, GetDate())<=180 --less then 6 month 
					and DATEDIFF(Day, OAM.OfferAcceptedStartDate, GetDate())>=30 -- more then month
					AND (
						RU.ResourceCoordinator IS NOT NULL
						OR RU.AccountManager IS NOT NULL
						)
					AND AWO.ActualWorkOrderID IS NULL
				ORDER BY ru.AccountManager
					,ru.ResourceCoordinator ASC

				SELECT *
				FROM #tbl
				WHERE AMuserID <> 0
					OR RCUserID <> 0

				SELECT DISTINCT AMuserID
					,RCUserID
				INTO #tblEmail
				FROM #tbl
				WHERE AMuserID <> 0
					OR RCUserID <> 0

				SELECT DISTINCT ut.*
				,(
					SELECT FM.Email
					FROM UserMaster UM WITH(NOLOCK)
						inner join UserCompanyTxn UCT WITH(NOLOCK)
							on uct.ClientAccountTypeID=1 and um.UserID=UCT.UserID
						inner join FromEmailMaster FM WITH(NOLOCK)
							on fm.FromEmailID=uct.FromEmailID
					WHERE UM.UserID = ut.RCUserID
					) AS RCEmail
				,(
					SELECT FM.Email
					FROM UserMaster UM WITH(NOLOCK)
						inner join UserCompanyTxn UCT WITH(NOLOCK)
							on uct.ClientAccountTypeID=1 and um.UserID=UCT.UserID
						inner join FromEmailMaster FM WITH(NOLOCK)
							on fm.FromEmailID=uct.FromEmailID
					WHERE UM.UserID = ut.AMuserID
					) AS AMEmail
				FROM #tblEmail ut

				DROP TABLE #tbl

				DROP TABLE #tblEmail
		--	END
		--END

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

