CREATE PROCEDURE [Usp_Service_Employment_Status_NotHired]
/*
	Author		:	Haresh Kyada
	Update date	:	02-Feb-2016
	Description	:	Get Employment Contract Status for Each previous week NotHired ...................
 	Parameters	:	Exec [Usp_Service_Employment_Status_NotHired]

	Changes History : 
	SrNo		Updated Date	Updated By				DESC.
	1			07-July-2023	Shailesh Desai			Added Bill Rate for Requiremen (output Column)
*/
AS
BEGIN
	BEGIN TRY
--		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		-- The # of rows affected ny the different commands
		-- does not interest the application, so turn NOCOUNT ON
		SET NOCOUNT ON

	DECLARE @LastWeekMonday DATETIME=DATEADD(dd,  0, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, GETDATE())) - 1, 0))	
	DECLARE @LastWeekSunday DATETIME=DATEADD(dd,  6, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, GETDATE())) - 1, 0))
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
		--By Nehal
		,JT.JobTitleText
		,CASE WHEN RR.BillRateFromClient IS NULL THEN ''
				ELSE '$' + CONVERT(VARCHAR, RR.BillRateFromClient)
			END AS BillRateFromClient
		,Owners=STUFF((SELECT ', '+  UM.DisplayUserName FROM RequirementAssignTxn RAS WITH (NOLOCK) 
			INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID=RAS.USERID WHERE ras.IsRequirementAssignedActive=1 AND  RAS.RequirementID = RM.RequirementID FOR XML PATH('')),1,1,'')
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
		LEFT OUTER JOIN JobTitleMaster JT WITH (NOLOCK) -- By Nehal
			ON RM.JobTitleID = JT.JobTitleID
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
		LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK)
			ON RR.RequirementID = RM.RequirementID
	WHERE oam.HiringStatusID=3
		AND OAM.ModifiedDate >=@LastWeekMonday
		AND OAM.ModifiedDate<=@LastWeekSunday
		AND (CONVERT(VARCHAR(15),OAM.OfferAcceptedEndDate,101) >= @LastWeekMonday or OAM.OfferAcceptedEndDate is null) --26th March, 2019 To avoid pulling past Not hired records


		SELECT LastWeekMonday =convert(varchar(15), @LastWeekMonday,101)
		 , LastWeekSunday   = convert(varchar(15),@LastWeekSunday,101)
			

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

