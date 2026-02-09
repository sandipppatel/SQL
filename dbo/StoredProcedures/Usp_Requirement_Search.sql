CREATE PROCEDURE [Usp_Requirement_Search]

/*=============================================
 Author		: Sandip Patel
 Create date	: 04-11-2015
 Description	: Search Requirements
					Task 1467-nikita --isPipelineReq
 Parameters	: Default parameters are Only Open Requirement means  status = 1 and Order by Job Title with Asc Order.
				
Exec Usp_Requirement_Search 1,200, 1, 120

EXEC	[dbo].[Usp_Requirement_Search]
		@PageNo = 1,
		@PageSize = 100,
		@IsAllRequirement = 1,
		@AccountTypeID = 1,
		@clientID = 0,
		@StatusID = 1,
		@OrderBy = N'PriorityDateFrom',
		@SortBy = N'DESC'


EXEC	[dbo].[Usp_Requirement_Search]
		@PageNo = 1,
		@PageSize = 100,
		@IsAllRequirement = 1,
		@AccountTypeID = 1,
		@clientID = 0,
		@StatusID = 1,
		@OrderBy = N'PriorityDateFrom',
		@SortBy = N'ASC',
			@OnlyPipelineRequirement  = 0,
			@PipelineStatusID   = 0,
			@StateID = 0

				
 =============================================
 */
--DECLARE
@PageNo INT = 1,
	@PageSize INT = 50,
	@IsAllRequirement bit = NULL,
	@UserID INT = NULL,
	@AccountTypeID INT = NULL,
	@SearchString VARCHAR(1500) = NULL,
	@ClientID INT = NULL,
	@StatusID INT = NULL , 
	@StartDate DATETIME = NULL,
	@EndDate DATETIME = NULL,
	@AccountManagerID INT = NULL,
	@VMSManagerID INT = null,
	@ResourceCoordinatorID INT = NULL,
	@RecruiterID INT = NULL,
	@RoleID INT = NULL,
	@OrderBy VARCHAR(50)='RequirementID',
	@SortBy VARCHAR(5)='ASC',
	@OnlyPipelineRequirement bit = NULL,
	@PipelineStatusID  bit = 0,
	@StateID INT = 0,
	@IsRAR BIT = 0,
	@IsVetsRequirement BIT = 0
AS
BEGIN
  BEGIN TRY
	Set NOCOUNT on
	
	DECLARE @FirstRec INT, @SCNT INT = 1 --, @IsVetsRequirementUser bit = 0    
	SELECT @FirstRec = (@PageNo - 1) * @PageSize
	CREATE TABLE #BasicSearchRequirement (RequirementID INT)
	CREATE TABLE #BasicSearchRequirementID (RequirementID INT)
	CREATE TABLE #TempRequirementIDs (RequirementID INT, ID INT Identity(1,1))
	
		IF @StartDate IS NULL OR @StartDate = ''
		BEGIN
			SET @StartDate = DATEADD(YEAR, -10, GETDATE())
		END

		IF @EndDate IS NULL OR @EndDate = ''
		BEGIN
			SET @EndDate = GETDATE()
		END

		--IF @UserID <> 0 AND @UserID IS NOT NULL
		--		BEGIN
		--			SET @IsVetsRequirementUser = CASE WHEN EXISTS (Select 1 from UserMaster UM WITH(NOLOCK) INNER JOIN RoleMaster RM WITH(NOLOCK) ON UM.RoleID = RM.RoleID WHERE RM.RoleName = 'Case Worker' and UM.UserID = @UserID) THEN 1
		--											--WHEN EXISTS (Select 1 from UserMaster UM WITH(NOLOCK) INNER JOIN RoleMaster RM WITH(NOLOCK) ON UM.RoleID = RM.RoleID WHERE RM.RoleID NOT IN (18,19)  and UM.UserID = @UserID) THEN 0
		--										ELSE 0 END 
		--		END  

		IF @OnlyPipelineRequirement > 0
			BEGIN
						-- Select 'hello'

				IF @IsAllRequirement=0 --if @all is 0 then search in only user assign else search in all requirement
					BEGIN
							INSERT INTO #BasicSearchRequirementID
							SELECT DISTINCT RM.RequirementID from RequirementMaster RM WITH	(NOLOCK)
							INNER JOIN RequirementAssignTxn RUT WITH(NOLOCK) ON RUT.RequirementID = RM.RequirementID and RUT.IsRequirementAssignedActive=1
							INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = RM.ClientID
							INNER JOIN (SELECT  ROW_NUMBER() OVER(PARTITION BY PipeLinedRequirementID ORDER BY RequirementPipelineTxnID DESC)RN,  
											PipeLinedRequirementID, IsActive
										FROM RequirementPipelineTxn WITH (NOLOCK) )X ON X.RN =1  AND X.PipeLinedRequirementID  = RM.RequirementID
							Where RUT.UserID= @UserID and CM.ClientAccountTypeID=@AccountTypeID	
							AND   (((@PipelineStatusID IS NOT NULL AND @PipelineStatusID = 1) AND  X.IsActive = 1) OR
											((@PipelineStatusID IS NOT NULL AND @PipelineStatusID = 0) AND  X.IsActive = 0)	OR
											((@PipelineStatusID IS NULL) AND  1 = 1))
									 
					END
				ELSE
					BEGIN
					if(@RoleID in(10,14,8))  --Search Associate,Team Lead,Recruiter
					BEGIN
							INSERT INTO #BasicSearchRequirementID
							SELECT DISTINCT RM.RequirementID FROM RequirementMaster RM WITH	(NOLOCK)
								INNER JOIN ClientMaster CM WITH(NOLOCK) on CM.ClientID = RM.ClientID
								INNER JOIN (SELECT  ROW_NUMBER() OVER(PARTITION BY PipeLinedRequirementID ORDER BY RequirementPipelineTxnID DESC)RN,  
											PipeLinedRequirementID, IsActive
										FROM RequirementPipelineTxn WITH (NOLOCK) )X ON X.RN =1  AND X.PipeLinedRequirementID  = RM.RequirementID
							
									WHERE CM.ClientAccountTypeID=@AccountTypeID
									AND   (((@PipelineStatusID IS NOT NULL AND @PipelineStatusID = 1) AND  X.IsActive = 1) OR
											((@PipelineStatusID IS NOT NULL AND @PipelineStatusID = 0) AND  X.IsActive = 0)	OR
											((@PipelineStatusID IS NULL) AND  1 = 1))
					END
					ELSE
					BEGIN
					 

							INSERT INTO #BasicSearchRequirementID
							SELECT DISTINCT RM.RequirementID FROM RequirementMaster RM WITH	(NOLOCK)	
							INNER JOIN (SELECT  ROW_NUMBER() OVER(PARTITION BY PipeLinedRequirementID ORDER BY RequirementPipelineTxnID DESC)RN,  
											PipeLinedRequirementID, IsActive, CreatedDate  
										FROM RequirementPipelineTxn WITH (NOLOCK) )X ON X.RN =1  and X.PipeLinedRequirementID  = RM.RequirementID
							WHERE  (((@PipelineStatusID IS NOT NULL AND @PipelineStatusID = 1) AND  X.IsActive = 1) OR
											((@PipelineStatusID IS NOT NULL AND @PipelineStatusID = 0) AND  X.IsActive = 0)	OR
											((@PipelineStatusID IS NULL) AND  1 = 1))
					END
				END
			END
		ELSE
			BEGIN


				IF @IsAllRequirement=0 --if @all is 0 then search in only user assign else search in all requirement
					BEGIN
					 
							INSERT INTO #BasicSearchRequirementID
							SELECT DISTINCT RM.RequirementID from RequirementMaster RM WITH	(NOLOCK)
							INNER JOIN RequirementAssignTxn RUT WITH(NOLOCK) ON RUT.RequirementID = RM.RequirementID and RUT.IsRequirementAssignedActive=1
							INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = RM.ClientID
							Where RUT.UserID= @UserID and CM.ClientAccountTypeID=@AccountTypeID	
							AND NOT EXISTS (SELECT 1 FROM RequirementPipelinetxn WITH (NOLOCK)  WHERE PipeLinedRequirementID = RM.RequirementID)
					END
				ELSE
					BEGIN
					if(@RoleID in(10,14,8) )--Search Associate,Team Lead,Recruiter
					BEGIN
							INSERT INTO #BasicSearchRequirementID
							SELECT DISTINCT RM.RequirementID FROM RequirementMaster RM WITH	(NOLOCK)
								INNER JOIN ClientMaster CM WITH(NOLOCK) on CM.ClientID = RM.ClientID
									WHERE CM.ClientAccountTypeID=@AccountTypeID
									AND NOT EXISTS (SELECT 1 FROM RequirementPipelinetxn WITH (NOLOCK)  WHERE PipeLinedRequirementID = RM.RequirementID)
					
					END
					ELSE
					BEGIN
							INSERT INTO #BasicSearchRequirementID
							SELECT DISTINCT RM.RequirementID FROM RequirementMaster RM WITH	(NOLOCK)	
							WHERE  NOT EXISTS (SELECT 1 FROM RequirementPipelinetxn WITH (NOLOCK)  WHERE PipeLinedRequirementID = RM.RequirementID)
		
					END
				END
			END
			

		INSERT INTO #BasicSearchRequirement
		SELECT * FROM #BasicSearchRequirementID 
		CREATE NONCLUSTERED INDEX IX_BasicSearchRequirementID_RequirementID ON  #BasicSearchRequirementID
		(
			RequirementID DESC
		)
		
		
		------------Basic Search 
		IF (@SearchString is not null and @SearchString <> '')
		BEGIN
				PRINT 'Search string'
				
				--Select  @SearchString = dbo.udf_ProperStringforFullTextSearch(@SearchString) ---replace(replace(@SearchString,char(147),char(34)),char(148),char(34))
			
				INSERT INTO #BasicSearchRequirement WITH(TABLOCKX)
					SELECT RM.RequirementID	
					  FROM RequirementSearchString RM  WITH (NOLOCK)  
					  WHERE CONTAINS(SearchString, @SearchString) 
					   AND EXISTS(SELECT 1 FROM #BasicSearchRequirementID WHERE RequirementID=rm.RequirementID)	
					UNION 
					SELECT RM.RequirementID	
					  FROM RequirementMASter RM  WITH (NOLOCK)  
					  WHERE CONTAINS((RequirementCode, RequirementJobDescription, ClientJobCode, ActualRequirement), @SearchString) 
					   AND EXISTS(SELECT 1 FROM #BasicSearchRequirementID WHERE RequirementID=rm.RequirementID)	
					UNION 					
					SELECT RM.RequirementID
					FROM RequirementMASter RM WITH (NOLOCK)
						  INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
						  INNER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
						  INNER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID              
						  WHERE CONTAINS(ZipCode, @SearchString) 
						  AND EXISTS(SELECT 1 FROM #BasicSearchRequirementID WHERE RequirementID=rm.RequirementID)						  
					UNION					
					SELECT RM.RequirementID
					FROM RequirementMASter RM WITH (NOLOCK)
						 INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
						 INNER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
						 INNER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
						 INNER JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID              
						  WHERE CONTAINS( CityName, @SearchString) 
						 AND EXISTS(SELECT 1 FROM #BasicSearchRequirementID WHERE RequirementID=rm.RequirementID)		
					UNION 
					
				 
					
					SELECT RM.RequirementID
					FROM RequirementMASter RM WITH (NOLOCK)            
						  INNER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID              
						  WHERE CONTAINS(JobTitleText, @SearchString) 
						   AND EXISTS(SELECT 1 FROM #BasicSearchRequirementID WHERE RequirementID=rm.RequirementID)	
					UNION 
					
					SELECT RM.RequirementID
					FROM RequirementMASter RM WITH (NOLOCK)            
						  INNER JOIN ClientMaster CMst ON RM.ClientID = CMst.ClientID WHERE CONTAINS(ClientName, @SearchString) 
						  AND EXISTS(SELECT 1 FROM #BasicSearchRequirementID WHERE RequirementID=rm.RequirementID)	 
					
				SET @SCNT = @SCNT+1
					
		END

		------------ Filter Requirement Criterias...............
		-------State Wise Search----------------
		IF @StateID <> 0
		BEGIN
				INSERT INTO #BasicSearchRequirement
				SELECT RM.RequirementID FROM RequirementMaster RM WITH	(NOLOCK) 
				LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
				LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
				LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
				LEFT OUTER JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID
				LEFT OUTER JOIN StateMASter SM WITH (NOLOCK) ON CM.StateID = SM.StateID
				WHERE SM.StateID=@StateID
				AND EXISTS(SELECT 1 FROM #BasicSearchRequirementID WHERE RequirementID=rm.RequirementID)		

				UNION 

				SELECT RM.RequirementID FROM RequirementMaster RM WITH	(NOLOCK) 
				LEFT OUTER JOIN RequirementOtherLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
				LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
				LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
				LEFT OUTER JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID
				LEFT OUTER JOIN StateMASter SM WITH (NOLOCK) ON CM.StateID = SM.StateID
				WHERE SM.StateID=@StateID
				AND EXISTS(SELECT 1 FROM #BasicSearchRequirementID WHERE RequirementID=rm.RequirementID)		


			SET @SCNT = @SCNT+1
		END
		------ Client Wise Search -----------
		IF @ClientID IS NOT NULL AND @ClientID <> 0
		BEGIN
				INSERT INTO #BasicSearchRequirement
				SELECT DISTINCT RM.RequirementID FROM RequirementMaster RM WITH	(NOLOCK)
				WHERE RM.ClientID=@ClientID
				AND EXISTS(SELECT 1 FROM #BasicSearchRequirementID WHERE RequirementID=rm.RequirementID)		
			SET @SCNT = @SCNT+1
		END
		------ Requirement Status Wise Search -----------
		IF @StatusID IS NOT NULL AND @StatusID <> 0
		BEGIN
				INSERT INTO #BasicSearchRequirement
				SELECT DISTINCT RM.RequirementID FROM RequirementMaster RM WITH	(NOLOCK)
				INNER JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID
				WHERE RST.StatusID = @StatusID
				AND EXISTS(SELECT 1 FROM #BasicSearchRequirementID WHERE RequirementID=rm.RequirementID)		
			SET @SCNT = @SCNT+1
		END
		------ Requirement Date Range Wise Search -----------
		IF @StartDate IS NOT NULL AND @StartDate <> 0
		BEGIN
				INSERT INTO #BasicSearchRequirement
				SELECT DISTINCT RM.RequirementID FROM RequirementMaster RM WITH	(NOLOCK)
				INNER JOIN RequirementDates RD WITH(NOLOCK) ON RD.RequirementID = RM.RequirementID
				WHERE CONVERT(DATE,RD.ModifiedDate) BETWEEN CONVERT(DATE,@StartDate) AND CONVERT(DATE,@EndDate)
				AND EXISTS(SELECT 1 FROM #BasicSearchRequirementID WHERE RequirementID=rm.RequirementID)		
			SET @SCNT = @SCNT+1
		END
		------ Account Manager of Requirement Search -----------
		IF @AccountManagerID IS NOT NULL AND @AccountManagerID <> 0
		BEGIN
				INSERT INTO #BasicSearchRequirement
				SELECT DISTINCT RM.RequirementID FROM RequirementMaster RM WITH	(NOLOCK)
				INNER JOIN RequirementUserTxn RUT WITH(NOLOCK) ON RUT.RequirementID = RM.RequirementID
				WHERE RUT.AccountManager = @AccountManagerID
				AND EXISTS(SELECT 1 FROM #BasicSearchRequirementID WHERE RequirementID=rm.RequirementID)		
			SET @SCNT = @SCNT+1
		END
		------ VMS Manager of Requirement Search -----------
		IF @VMSManagerID IS NOT NULL AND @VMSManagerID <> 0
		BEGIN
				INSERT INTO #BasicSearchRequirement
				SELECT DISTINCT RM.RequirementID FROM RequirementVMSManager RM WITH	(NOLOCK)
				INNER JOIN ClientContactTxn RUT WITH(NOLOCK) ON RUT.ClientContactTxnID = RM.ClientContactTxnID
				WHERE RUT.ClientContactTxnID= @VMSManagerID
				AND EXISTS(SELECT 1 FROM #BasicSearchRequirementID WHERE RequirementID=rm.RequirementID)		
			SET @SCNT = @SCNT+1
		END
		------ Resource Co-ordinator of Requirement Search -----------
		IF @ResourceCoordinatorID IS NOT NULL AND @ResourceCoordinatorID <> 0
		BEGIN
				INSERT INTO #BasicSearchRequirement
				SELECT DISTINCT RM.RequirementID FROM RequirementMaster RM WITH	(NOLOCK)
				INNER JOIN RequirementUserTxn RUT WITH(NOLOCK) ON RUT.RequirementID = RM.RequirementID
				WHERE RUT.ResourceCoordinator = @ResourceCoordinatorID
				AND EXISTS(SELECT 1 FROM #BasicSearchRequirementID WHERE RequirementID=rm.RequirementID)		
			SET @SCNT = @SCNT+1
		END
		------ Recruiter of Requirement Search -----------
		IF @RecruiterID IS NOT NULL AND @RecruiterID <> 0
		BEGIN
				INSERT INTO #BasicSearchRequirement
				
				SELECT RM.RequirementID FROM RequirementMaster RM WITH	(NOLOCK)
				INNER JOIN RequirementUserTxn RUT WITH(NOLOCK) ON RUT.RequirementID = RM.RequirementID
				WHERE RUT.TeamLead = @RecruiterID
				UNION 
				SELECT RM.RequirementID FROM RequirementMaster RM WITH	(NOLOCK)
				INNER JOIN RequirementAssignTxn RUT WITH(NOLOCK) ON RUT.RequirementID = RM.RequirementID
				WHERE RUT.UserID= @RecruiterID
				AND EXISTS(SELECT 1 FROM #BasicSearchRequirementID WHERE RequirementID=rm.RequirementID)		
			SET @SCNT = @SCNT+1
		END


 DECLARE @TCount Int 

    ;WITH CTE AS(
 		SELECT  ROW_NUMBER() OVER(PARTITION BY RequirementID  ORDER BY  RequirementID) RN, RequirementID
		FROM #BasicSearchRequirement
	)
	SELECT  @TCount = Count(1) FROM CTE WITH(NOLOCK) WHERE RN = @SCNT



	;WITH CTE AS(
 		SELECT  ROW_NUMBER() OVER(PARTITION BY RequirementID  ORDER BY  RequirementID) RN, RequirementID
		FROM #BasicSearchRequirement
	)
	INSERT INTO #TempRequirementIDs(RequirementID)
	SELECT  CTE.RequirementID  
	   FROM CTE WITH(NOLOCK)
	   INNER JOIN RequirementMASter RM WITH (NOLOCK) ON CTE.RequirementID=rm.RequirementID
	 LEFT OUTER JOIN 
					(
						SELECT  RequirementID, MAX(PriorityDateFrom)AS PriorityDateFrom,IsPriority FROM RequirementPriorityStartDate WITH	(NOLOCK) WHERE IsPriority=1 
						GROUP BY RequirementID,IsPriority  
					)ReqPriorSort ON ReqPriorSort.RequirementID = RM.RequirementID
				  LEFT JOIN RequirementPointsTxn RPT WITH(NOLOCK) ON RPT.RequirementID = RM.RequirementID
				  JOIN ClientMaster CLM WITH (NOLOCK) ON RM.ClientID = CLM.ClientID     
				  LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID 
	   WHERE RN = @SCNT
    			AND RM.IsRAR = @IsRAR 
			AND (( @AccountTypeID <> 3 AND RM.IsVetsRequirement = @IsVetsRequirement) OR  (@AccountTypeID = 3 AND 1=1))
		ORDER BY 				
					CASE WHEN @OrderBy = 'JobTitleText' and @SortBy='ASC' THEN JT.JobTitleText
						END ASC,
					CASE WHEN @OrderBy = 'JobTitleText' and @SortBy='DESC' THEN JT.JobTitleText
						END DESC, 
					CASE WHEN @OrderBy = 'ClientName' and @SortBy='ASC'  THEN CLM.ClientName
						END ASC,
					CASE WHEN @OrderBy = 'ClientName' and @SortBy='DESC' THEN CLM.ClientName
						END DESC,

					CASE WHEN @OrderBy = 'DueDate' and @SortBy='ASC'  THEN RM.DueDate
						END ASC,
					CASE WHEN @OrderBy = 'DueDate' and @SortBy='DESC' THEN RM.DueDate
						END DESC,

					CASE WHEN @OrderBy = 'ClientJobCode' and @SortBy='ASC'  THEN RM.ClientJobCode
						END ASC,
					CASE WHEN @OrderBy = 'ClientJobCode' and @SortBy='DESC' THEN RM.ClientJobCode
						END DESC,

					CASE WHEN @OrderBy = 'RequirementID' and (@SortBy ='ASC' OR @SortBy ='DESC') THEN RM.RequirementID
						END DESC,
					CASE WHEN @OrderBy = 'PriorityDateFrom' and (@SortBy ='ASC' OR @SortBy is null OR @SortBy = '')
						THEN  ReqPriorSort.RequirementID 
						END ASC,
					CASE WHEN @OrderBy = 'PriorityDateFrom' and @SortBy='DESC' 
						THEN  ReqPriorSort.RequirementID 
						END DESC,
				    
				    
				     CASE WHEN @OrderBy = 'SystemPriority' and @SortBy='ASC'  THEN ReqPriorSort.RequirementID 
						END ASC, 

					CASE WHEN @OrderBy = 'SystemPriority' and @SortBy='ASC' THEN RPT.Points
						END ASC,


					CASE WHEN @OrderBy = 'SystemPriority' and @SortBy='DESC'  THEN ReqPriorSort.RequirementID 
						END DESC, 

					CASE WHEN @OrderBy = 'SystemPriority' and @SortBy='DESC' THEN RPT.Points
						END DESC
		OFFSET @FirstRec ROWS  FETCH  NEXT @PageSize Rows ONLY OPTION(RECOMPILE);


	----------- Search Based on All Requirement  

		SELECT 	RM.RequirementID, 
		RequirementCode = CASE WHEN (CLM.ClientName like '%ITCS%' AND (RM.ClientJobCode IS NOT NULL OR RM.ClientJobCode <> '')) THEN RM.RequirementCode +' - '+ RM.ClientJobCode ELSE RM.RequirementCode END, -- FOR DOITT - ITCS4 client
		COALESCE(CM.CityName+',', '')+ COALESCE(SM.StateShortName+',', '') + ISNULL(ZCM.ZIPCode, '') AS RequirementAddress,
		JT.JobTitleText,
		CLM.ClientName,
		RD.CreatedDate,
		RD.ModifiedDate,
		STUFF((SELECT ', '+  SearchString FROM RequirementSearchString RSS WITH (NOLOCK) 
		-----START Added by Nehal T - 06/12/2017 ----
		WHERE RequirementSearchStringID IN
		  (
			 SELECT MIN(RequirementSearchStringID)
			 FROM RequirementSearchString RSSS  WITH(NOLOCK)
			 WHERE RSSS.RequirementID = RM.RequirementID
			 GROUP BY SearchString
		  )
		--WHERE RSS.RequirementID = RM.RequirementID 
		----------------------------------------------
		FOR XML PATH('')),1,1,'')
		as SearchString,
		RUC.RequirementUpdateClientText,
		RR.BillRateFromClient, 
		RR.PayRateToCandidate,
		isnull(FORMAT(RM.DueDate,'MM/dd/yyyy'),FORMAT(RM.RequirementCloseTentativeDate,'MM/dd/yyyy')) AS RequirementCloseTentativeDate,
		Owners=STUFF((SELECT ', '+  UM.DisplayUserName FROM RequirementAssignTxn RAS WITH (NOLOCK) 
			INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID=RAS.USERID WHERE ras.IsRequirementAssignedActive=1 AND  RAS.RequirementID = RM.RequirementID FOR XML PATH('')),1,1,'')
		,ISNULL(TSubmission.TotalSubmission,0) AS TotalSubmission,
		ISNULL(RTS.ReadyToSubmit,0) ReadyToSubmit,
		ISNULL(ASb.ActiveSubmission,0) ActiveSubmission, 
		ISNULL(CASE 
		WHEN PositionsOpened = 0
			OR PositionsOpened IS NULL
		THEN	CASE 
					WHEN Slots = 0
						OR Slots IS NULL
						THEN 1 - ( ISNULL(ASb.ActiveSubmission,0) )
					ELSE Slots - ( ISNULL(ASb.ActiveSubmission,0) )
					END
		ELSE	CASE 
				WHEN Slots = 0
					OR Slots IS NULL
					THEN PositionsOpened - ( ISNULL(ASb.ActiveSubmission,0)	)
				ELSE (PositionsOpened * Slots) - ( ISNULL(ASb.ActiveSubmission,0) )
				END
		END,0) AS RequiredSubmission, 
			 (SELECT COUNT(requirementID) 
                            FROM EmailReceiveFromSvcMaster rvc WITH(NOLOCK)
								LEFT OUTER JOIN EmailReceiveFromSvcRequirement EReq WITH(NOLOCK)
									ON EReq.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID
								LEFT OUTER JOIN EmailReceiveFromSvcCandidate rvcCan WITH(NOLOCK) 
									ON rvcCan.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID
								LEFT OUTER JOIN CandidateMaster cm WITH(NOLOCK)
									ON cm.CandidateID=rvcCan.CandidateID
		                    WHERE RequirementID IS NOT NULL AND RequirementID=rm.RequirementID
		                    AND EmailFrom<>'MicrosoftExchange329e71ec88ae4615bbc36ab6ce41109e@rangam.com'
		                    )as MailIn,(SELECT COUNT(requirementID) 
                            FROM dbo.vw_EmailToCandidate etc With(NOLOCK)
								LEFT OUTER JOIN EmailToCandidateTxn ETXN WITH(NOLOCK) 
									ON ETXN.EmailToCandidateID = etc.EmailToCandidateID
                            WHERE RequirementID = rm.RequirementID) AS MailOut

		, @TCount AS TotalCount
		,ReqPriorSort.IsPriority
		,Approved=CONVERT(BIT,(CASE WHEN RUT.IsTLApproved=1 and Rut.IsRCApproved=1 THEN 1 ELSE 0 END))
		,ST.StatusName 
		,CASE WHEN  RM.DueDate IS NOT NULL THEN
				FORMAT(RM.DueDate, 'MM/dd/yyyy') 
				ELSE '-' END as DueDate
		,IsPipelineReq=case when EXISTS(Select 1 from RequirementPipelineTxn  WITH(NOLOCK)
															WHERE PipeLinedRequirementID=rm.RequirementID)
							then 1 else 0 end
		,TotalRejected=vRJT.TotalRejected
		,CallConfirmedOnPriority = (					
				SELECT count(0) from Selection S with (nolock) 			
				left join (select CandidateID,RequirementID,count(0) as cnt from 
					CandidateCallConversationTxn cct WITH (NOLOCK)
					group by CandidateID,RequirementID
					)CCall on   CCall.CandidateID=s.CandidateID and CCall.RequirementID = s.RequirementID
					where s.PriorityID=1 and s.RequirementID=rm.RequirementID and CCall.cnt is null
							)
		   ,SUM(CASE WHEN (					
				SELECT count(0) from Selection S with (nolock) 			
				left join (select CandidateID,RequirementID,count(0) as cnt from 
					CandidateCallConversationTxn cct WITH (NOLOCK)
					group by CandidateID,RequirementID
					)CCall on   CCall.CandidateID=s.CandidateID and CCall.RequirementID = s.RequirementID
					where s.PriorityID=1 and s.RequirementID=rm.RequirementID and CCall.cnt is null
							) >= 1 THEN 1 ELSE 0 END) OVER() AS CallConfirmedOnPriorityCount
		  ,SUM(CASE WHEN  DATEDIFF(hh,RD.CreatedDate,GETDATE()) >= 24 and ISNULL(TSubmission.TotalSubmission,0)  = 0 then 1 else 0 end) OVER() Requirement24hrswith0Submissions
		  ,SUM(CASE WHEN  DATEDIFF(hh,RD.CreatedDate,GETDATE()) <= 24 THEN 1 ELSE 0 END ) OVER() Requirement24hrswithHighPriority
		  ,SUM(CASE WHEN RUT.IsTLApproved=1 and Rut.IsRCApproved=1 THEN 0 ELSE 1 END)  OVER() ApprovedCount
		  ,SUM(CASE WHEN ReqPriorSort.IsPriority = 1 THEN 1 ELSE 0 END) OVER() IsPriorityCount		  
		  ,RPT.Points
		  ,RequirementPriorityComments=STUFF((SELECT '+, '+  RPS.Comments + '--' + CONVERT(VARCHAR, RPS.PriorityDateFrom, 101) FROM RequirementPriorityStartDate RPS WITH (NOLOCK) 
			WHERE RPS.RequirementID = RM.RequirementID ORDER BY RPS.PriorityID DESC FOR XML PATH('')),1,2,'')
		FROM #TempRequirementIDs bsm INNER JOIN RequirementMASter RM WITH (NOLOCK) ON bsm.RequirementID=rm.RequirementID
				  LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
				  LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
				  LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
				  LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
				  LEFT OUTER JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID
				  LEFT OUTER JOIN StateMASter SM WITH (NOLOCK) ON CM.StateID = SM.StateID
				  JOIN ClientMaster CLM WITH (NOLOCK) ON RM.ClientID = CLM.ClientID     
				  JOIN ClientAccountType CATM WITH(NOLOCK) ON CATM.ClientAccountTypeID = CLM.ClientAccountTypeID
				  LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID 
				  LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID      
				  LEFT OUTER JOIN RequirementUpdateClient RUC WITH (NOLOCK) ON RUC.RequirementID = RM.RequirementID      
				  LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID      
				  LEFT OUTER  JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID
				  LEFT OUTER  JOIN StatusMaster ST WITH(NOLOCK) ON RST.StatusID = ST.StatusID
				  LEFT OUTER JOIN vw_TotalSubmission TSubmission WITH(NOLOCK) ON TSubmission.RequirementID = RM.RequirementID   
				  LEFT OUTER JOIN vw_ReadyToSubmit RTS WITH(NOLOCK) ON RTS.RequirementID = RM.RequirementID	
				  LEFT OUTER JOIN vw_ActiveSubmission ASb WITH(NOLOCK) ON ASb.RequirementID = RM.RequirementID  
				  LEFT OUTER JOIN vw_TotalRejected vRJT WITH(NOLOCK) ON vRJT.RequirementID = RM.RequirementID  
				  LEFT OUTER JOIN 
					(
						SELECT  RequirementID, MAX(PriorityDateFrom)AS PriorityDateFrom,IsPriority FROM RequirementPriorityStartDate WITH	(NOLOCK) WHERE IsPriority=1 
						GROUP BY RequirementID,IsPriority  
					)ReqPriorSort ON ReqPriorSort.RequirementID = RM.RequirementID
				  LEFT JOIN RequirementPointsTxn RPT WITH(NOLOCK) ON RPT.RequirementID = RM.RequirementID
		  WHERE RM.IsRAR = @IsRAR 
		--	WHERE RM.IsRAR = @IsRAR 
		--	AND (( @AccountTypeID <> 3 AND RM.IsVetsRequirement = @IsVetsRequirement) OR  (@AccountTypeID = 3 AND 1=1))
		ORDER BY ID
					
		--OFFSET @FirstRec ROWS  FETCH  NEXT @PageSize Rows ONLY OPTION(RECOMPILE);
 
		DROP TABLE #BasicSearchRequirement 
		DROP TABLE #BasicSearchRequirementID 
		DROP TABLE #TempRequirementIDs 
	
 

  SET NOCOUNT OFF

  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;

END

GO

