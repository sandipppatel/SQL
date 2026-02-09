CREATE PROCEDURE [Usp_Service_OnBoardingReminder]
/*
	Author		:	Haresh
	Created date:	24-Aug-2014
	Description :	List of On Boarding Reminder ...
 	Parameters	:	Exec [Usp_Service_OnBoardingReminder]

	Srno.				ModifiedBy						ModifiedOn					Comments
	1.					Brijesh							17-03-2025					Action: On-boarding Update (Send notification to SA_JPMC@rangam.com for jpmc jobs)
*/
AS
BEGIN
	BEGIN TRY
		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

		IF OBJECT_ID('tempdb..#tbl') IS NOT NULL
		BEGIN
			DROP TABLE #tbl
		END

 

			SELECT ROW_NUMBER() OVER (
					ORDER BY S.SelectionID
					) AS RecordNo
				,CM.FirstName + ' ' + ISNULL(CM.LastName, '') AS 'CandidateName'
				,RM.RequirementCode
				,JTM.JobTitleText
				,CL.ClientName
				,OAM.OfferAcceptedStartDate
				,OAM.OfferAcceptedEndDate
				,isnull(AMuser.UserID, 0)+isnull(SDM.UserID, 0)+isnull(TeamLead.UserID,0) AS AMuserID
				,AMEmail=case when RM.clientid= 254 
				then 'sa_jpmc@rangam.com' 
				else REPLACE(Concat(AMuser.useremail, ';',SDM.useremail,';',TeamLead.useremail),';;',';')  end
				,CL.ClientAccountTypeID
				,Comment =STUFF((
                               SELECT top 1 ', '+ REPLACE(REPLACE([dbo].[udf_StripHTML](Comments),'<br />',''),'&nbsp;',' ') --Comments
                               FROM OfferAcceptedCommentTxn oct WITH(NOLOCK) 
								where Oct.OfferAcceptedID = Oam.OfferAcceptedID
								ORDER BY oct.CreatedDate DESC
                               FOR XML PATH('')
                                ), 1, 1, '')
			INTO #tbl
			FROM Selection S WITH(NOLOCK)
			INNER JOIN SingleSelection SS WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
			INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID
			INNER JOIN RequirementMaster RM WITH(NOLOCK) ON S.RequirementID = RM.RequirementID
			INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
			LEFT OUTER JOIN RequirementUserTxn RU WITH(NOLOCK) ON RU.RequirementID = RM.RequirementID
			LEFT OUTER JOIN UserMaster AMuser WITH(NOLOCK) ON AMuser.UserID = RU.AccountManager
			LEFT OUTER JOIN UserMaster SDM WITH(NOLOCK) ON SDM.UserID = RU.SDMID
			LEFT OUTER JOIN UserMaster TeamLead WITH(NOLOCK) ON TeamLead.UserID = RU.TeamLead

			INNER JOIN ClientMaster CL WITH(NOLOCK) ON RM.ClientID = CL.ClientID
			INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
			INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
			INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
			INNER JOIN HiringStatusMaster HSM WITH(NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
			LEFT JOIN  
				(
					SELECT OfferAcceptedID FROM OfferAcceptedCommentTxn oct WITH(NOLOCK) 
					where DATEADD(dd, 0, DATEDIFF(dd, 0, oct.CreatedDate)) = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))
					GROUP BY OfferAcceptedID 
				)Commnets ON Commnets.OfferAcceptedID=OAM.OfferAcceptedID
		    WHERE SS.ActionID = 7  
		     AND MS.ActionTaken = 7  
		     AND RM.ClientID<>110  
		     AND HSM.HiringStatusID=1  
	
			SELECT *
			FROM #tbl
			WHERE AMuserID <> 0


			SELECT DISTINCT AMuserID
				,ClientAccountTypeID
				,REPLACE(AMEmail,';;',';')AMEmail
			FROM #tbl
			WHERE AMuserID <> 0
			
			DROP TABLE #tbl
		--END

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

