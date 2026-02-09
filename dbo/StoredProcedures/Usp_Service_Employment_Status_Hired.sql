CREATE PROCEDURE [Usp_Service_Employment_Status_Hired]
/*
	Author		:	Haresh Kyada
	Update date	:	02-Feb-2016
	Description	:	Get Employment Contract Status for Each previous week of Hired ...................
 	Parameters	:	Exec [Usp_Service_Employment_Status_Hired]
*/
AS
BEGIN
	BEGIN TRY
--		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		-- The # of rows affected ny the different commands
		-- does not interest the application, so turn NOCOUNT ON
		SET NOCOUNT ON
		SELECT  ROW_NUMBER() OVER (
				ORDER BY Ss.SelectionID ASC
			) AS 'Rownum'
			,StartDate=CONVERT(VARCHAR(15),OAM.OfferAcceptedStartDate,101)
			,EndDate=CONVERT(VARCHAR(15),OAM.OfferAcceptedEndDate,101)
			,ClientNameAndVMS=concat(nullif(CLI.ClientName,''),+ ' / ' + CCT.ClientContactName)
			,RM.RequirementCode
			,CandidateName=ISNULL(nullif(CONCAT(CM.FirstName,' ',NULLIF(CONCAT(CM.LastName,' '),' ')),''),cm.Email)
			,OAM.Comment
			,AccountManager=AM.DisplayUserName
			,TeamLead=TL.DisplayUserName
	
		FROM OfferAcceptedMaster OAM WITH(NOLOCK)
			INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)
				ON oTxn.OfferAcceptedID=oam.OfferAcceptedID
			INNER JOIN MultipleSelection MS WITH(NOLOCK) 
				ON MS.MultipleSelectionID=oTxn.MultipleSelectionID
					AND MS.ActionTaken=7
			INNER JOIN Selection SS WITH(NOLOCK)
				ON SS.SelectionID=MS.SelectionID
			INNER JOIN CandidateMaster CM WITH(NOLOCK)
				ON CM.CandidateID=SS.CandidateID

			INNER JOIN RequirementMaster RM WITH(NOLOCK)
				ON RM.RequirementID=SS.RequirementID
			INNER JOIN ClientMaster CLI WITH(NOLOCK)
				ON CLI.ClientID=RM.ClientID
			LEFT JOIN RequirementVMSManager RVM WITH(NOLOCK)
				ON RVM.RequirementID=RM.RequirementID
			LEFT JOIN ClientContactTxn CCT WITH(NOLOCK)
				ON CCT.ClientContactTxnID=RVM.ClientContactTxnID
			LEFT JOIN RequirementUserTxn RUT WITH(NOLOCK)
				ON RUT.RequirementID=RM.RequirementID
			LEFT OUTER JOIN UserMaster AM WITH (NOLOCK)
				ON AM.UserID=RUT.AccountManager
			LEFT OUTER JOIN UserMaster TL WITH (NOLOCK)
				ON TL.UserID=RUT.TeamLead
		
		WHERE oam.HiringStatusID=2
			AND OAM.ModifiedDate >=DATEADD(dd,  0, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, GETDATE())) - 1, 0))
			AND OAM.ModifiedDate<=DATEADD(dd,  6, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, GETDATE())) - 1, 0))
			AND RM.ClientID<>110

		SELECT LastWeekMonday   =convert(varchar(15), DATEADD(dd,  0, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, getdate())) - 1, 0)),101)
			 , LastWeekSunday   = convert(varchar(15),DATEADD(dd,  6, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, getdate())) - 1, 0)),101)
			

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

