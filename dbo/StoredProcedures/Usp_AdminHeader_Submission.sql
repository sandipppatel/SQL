
CREATE PROCEDURE [Usp_AdminHeader_Submission]
/*
Author		: Haresh
Created On	: 25/08/2015
Description	: AdminHeader Submission details.
Parameters	: 
		EXEC  [dbo].[Usp_AdminHeader_Submission]
				@PageNo = 1,
				@PageSize = 500,
				@ActionID = 3,
				@StartDate = N'2015-07-01',
				@EndDate = N'2015-08-26',
				@LocationID  = 1 
				 
*/
	@PageNo INT = 1
	,@PageSize INT = 10
	,@ActionID int=0
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@LocationID INT  = 1
	,@OrderBy varchar(50)='MultipleSelectionID'
	,@SortBy varchar(5)='DESC'
	,@ClientAccountTypeID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

		IF @PageSize IS NULL
			BEGIN
				SET @PageSize = 10
			END
		
		
		DECLARE @firstRecord INT
		SET @firstRecord = (@pageNo - 1) * @pageSize 

		
		IF @StartDate IS NULL
			BEGIN
				SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))
			END

		IF @EndDate IS NULL
			BEGIN
				SET @EndDate = GETDATE()
			END;

		IF @LocationID = 0 OR @LocationID IS NULL	
			BEGIN
				SET @LocationID = 1
			END;
		
		CREATE Table #UserByLocation(UserID int)
		
		--get  user by location
		IF @LocationID = 1
			BEGIN
				INSERT INTO #UserByLocation
					SELECT UserID FROM UserMaster WITH(NOLOCK)
			END
		ELSE
			BEGIN
				INSERT INTO #UserByLocation
					SELECT UserID FROM UserMaster WITH(NOLOCK) WHERE LocationID=@LocationID
			END

		-- get requirement ats by client account
		CREATE Table #ClientAccountRequirment(RequirementID int)
		IF @ClientAccountTypeID=0
			BEGIN
				SET @ClientAccountTypeID=NULL
			END


		INSERT INTO #ClientAccountRequirment
				SELECT rm.RequirementID
					FROM RequirementMaster RM WITH(NOLOCK) 
						INNER JOIN ClientMaster CLIENT WITH(NOLOCK) ON RM.ClientID=CLIENT.ClientID
					WHERE CLIENT.ClientAccountTypeID=ISNULL(@ClientAccountTypeID,CLIENT.ClientAccountTypeID)	
	 


		
		SELECT COUNT(MS.MultipleSelectionID) OVER() TotalCount
			,CMs.ClientName
			,isnull(cct.ClientContactName,'') as VendorManager
			,isnull(cct.ContactNumber,'') as ContactNumber
			,RM.RequirementCode
			,ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.Email)AS CandidateName
			,CM.Email
			,CM.Home
			,CM.Mobile
			,CM.Fax
			,CM.Work
			,CM.WorkExt
			,am.ActionName as CurrentAction
			,SU.SubmissionDate as 'ActionTakenDate'
			,isnull(RC.DisplayUserName,'--') as SubmittedFor
			,UM.DisplayUserName as SubmittedBy
			,CM.CandidateID
			,RM.RequirementID
			,JTM.JobTitleText
			,SubmissionStatus=case when sm.SubmissionStatus=1 then 'Pending' else 'Submit' end
			,CTM.CityName +','+ STM.StateShortName AS Location
		FROM MultipleSelection MS WITH (NOLOCK) 
			INNER JOIN SingleSelection SS WITH (NOLOCK) 					on ss.SelectionID=MS.SelectionID
			INNER JOIN Selection S WITH (NOLOCK) 					on S.SelectionID=Ms.SelectionID
			INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK)					ON ST.MultipleSelectionID = MS.MultipleSelectionID
			INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) 					ON SM.SubmissionID = ST.SubmissionID
			LEFT JOIN dbo.SubmissionByUser AS SU WITH (NOLOCK) ON SU.submissionId = SM.SubmissionID
			INNER JOIN CandidateMaster CM WITH (NOLOCK) 					on S.CandidateID=CM.CandidateID
			INNER JOIN RequirementMaster RM  WITH (NOLOCK) 					on S.RequirementID=RM.RequirementID	
			INNER JOIN JobTitleMaster JTM  WITH (NOLOCK) 					on JTM.JobTitleID=RM.JobTitleID
			INNER JOIN ClientMaster CMs WITH (NOLOCK) 					on cms.ClientID=RM.ClientID
			LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK) 					on Rvm.RequirementID=RM.RequirementID
			LEFT JOIN ClientContactTxn CCT WITH (NOLOCK) 					on cct.ClientContactTxnID=rvm.ClientContactTxnID
			INNER JOIN ActionMaster AM WITH (NOLOCK) 					on SS.ActionID=AM.ActionID
			LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) 					on RUT.RequirementID=RM.RequirementID
			LEFT JOIN UserMaster RC WITH (NOLOCK) 					on RC.UserID=RUt.ResourceCoordinator
			INNER JOIN UserMaster UM WITH (NOLOCK)					on um.UserID=Ms.UserID
			LEFT JOIN  CandidateContactTxn CCTX WITH (NOLOCK)		on CCTX.CandidateID=CM.CandidateID
			LEFT JOIN AddressMaster ADM WITH (NOLOCK)		on ADM.AddressID = CCTX.AddressID
			LEFT JOIN ZIPCodeMaster ZM WITH (NOLOCK)		on ZM.ZIPCodeID= ADM.ZIPCodeID
			LEFT JOIN CityMaster CTM WITH (NOLOCK)		on CTM.CityID= ZM.CityID
			LEFT JOIN StateMaster STM WITH (NOLOCK)		on STM.StateID=CTM.StateID	
			INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
			INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
		WHERE SS.ActionID >= @ActionID 
			AND SM.SubmissionStatus = 2
			--AND SS.ActionID Not IN (8,9,10)
			AND MS.ActionTaken = 3
			AND CAST( MS.ActionTakenDate AS DATE) 
				BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATE)
					AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATE)			 		
		ORDER BY CASE WHEN @OrderBy = 'JobTitleText' and @SortBy='ASC' THEN JTM.JobTitleText
						END ASC,
					CASE WHEN @OrderBy = 'JobTitleText' and @SortBy='DESC' THEN JTM.JobTitleText
						END DESC, 
					CASE WHEN @OrderBy = 'ClientName' and @SortBy='ASC'  THEN CMs.ClientName
						END ASC,
					CASE WHEN @OrderBy = 'ClientName' and @SortBy='DESC' THEN CMs.ClientName
						END DESC,
					CASE WHEN @OrderBy = 'RequirementID' and @SortBy='DESC' THEN RM.RequirementID
						END DESC,
					 CASE WHEN @OrderBy = 'RequirementID' and @SortBy='ASC' THEN RM.RequirementID
						END DESC,
					 CASE WHEN @OrderBy = 'MultipleSelectionID' and @SortBy='ASC' THEN Ms.MultipleSelectionID
						END ASC,
					 CASE WHEN @OrderBy = 'MultipleSelectionID' and @SortBy='DESC' THEN Ms.MultipleSelectionID
						END DESC,
					 CASE WHEN @OrderBy = 'SubmittedBy' and @SortBy='ASC' THEN UM.DisplayUserName
						END ASC,
					 CASE WHEN @OrderBy = 'SubmittedBy' and @SortBy='DESC' THEN UM.DisplayUserName
						END DESC	
						
		OFFSET @FIRSTRECORD ROWS
		FETCH NEXT @PAGESIZE ROWS ONLY OPTION (RECOMPILE);

		DROP TABLE #UserByLocation
		DROP TABLE #ClientAccountRequirment
		
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

