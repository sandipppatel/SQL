CREATE PROCEDURE [Usp_Portal_Usage_Details]
/*
Author		: Haresh Kyada
Created On	: 14/11/2015
Description	: Submission Level Portal usages report 
*/
	 @PageNo INT=1
	,@PageSize INT=20
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@ClientID INT=NULL
AS
BEGIN
	BEGIN TRY
		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

		IF @StartDate IS NULL
		BEGIN
			SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))
		END

		IF @EndDate IS NULL
		BEGIN
			SET @EndDate = GETDATE()
		END;
		IF @ClientID=0
		BEGIN
			SET @ClientID=null
		END;

			

	IF @PageSize IS NULL
		SET @PageSize = 10

	DECLARE @firstRecord INT
	SET @firstRecord = (@pageNo - 1) * @pageSize



		SELECT	CM.ClientName
				,RM.RequirementCode
				,RM.RequirementOpenDate
				,Location=CMa.CityName +', '+SMa.StateShortName +', '+ZM.ZIPCode
				,JTM.JobTitleText
				,CandidateName=ISNULL(nullif(CONCAT(CC.FirstName,' ',NULLIF(CONCAT(CC.LastName,' '),' ')),''),CC.EMAIL)
				,CC.CandidateID
				,RM.RequirementID	
				,pnm.PortalNameText			
				,Count(1) Over() as TotalCount
		FROM MultipleSelection MS 
			INNER JOIN SubmissionTXN ST  WITH(NOLOCK) 
				ON st.MultipleSelectionID=Ms.MultipleSelectionID
			INNER JOIN Selection S WITH(NOLOCK) 
				ON s.SelectionID=Ms.SelectionID
			INNER JOIN SingleSelection SS WITH(NOLOCK) 
				ON Ss.SelectionID=S.SelectionID
			INNER JOIN RequirementMaster RM WITH(NOLOCK)
				ON RM.RequirementID=S.RequirementID
			INNER JOIN JobTitleMaster JTM WITH(NOLOCK)
				ON JTM.JobTitleID=RM.JobTitleID
			LEFT join ClientMaster CM  WITH(NOLOCK)						
				ON CM.ClientID=RM.ClientID
			LEFT JOIN RequirementLocation RL  WITH(NOLOCK)
				ON RL.RequirementID=RM.RequirementID
			LEFT JOIN AddressMaster AMS  WITH(NOLOCK)
				ON AMS.AddressID=RL.AddressID
			LEFT JOIN ZIPCodeMaster ZM  WITH(NOLOCK)
				ON ZM.ZIPCodeID=AMS.ZIPCodeID
			LEFT JOIN CityMaster CMa  WITH(NOLOCK)
				ON CMa.CityID=ZM.CityID
			LEFT JOIN StateMaster SMa  WITH(NOLOCK)
				ON SMa.StateID=Cma.StateID						
			INNER JOIN SubmissionMaster SM WITH(NOLOCK) 
				ON SM.SubmissionID=ST.SubmissionID
			INNER JOIN CandidatePortal CP WITH(NOLOCK) 
				ON CP.CandidateID=S.CandidateID
			INNER JOIN PortalNameMaster PNM WITH(NOLOCK) 
				ON PNM.PortalNameID=CP.PortalNameID
			INNER JOIN CandidateMaster CC  WITH(NOLOCK)
				ON CC.CandidateID=S.CandidateID
		WHERE ActionTaken=3 
				AND SM.SubmissionStatus=2
				AND ActionTaken NOT IN (8,10) 
				AND ActionTakenDate between @StartDate and @EndDate
				AND RM.ClientID=Isnull(@ClientID,RM.ClientID)		
		ORDER BY S.CandidateID 
		OFFSET @firstRecord  Rows 
				Fetch Next @pageSize ROws Only OPTION (RECOMPILE);
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

