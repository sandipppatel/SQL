



CREATE PROCEDURE  [Usp_Report_DailySubmission]
/*
	Author		: Sandip Patel
	Created On	: 29/09/2015
	Decription	: Get DailySubmittion Details for report...
	Test Case 1	:	
		Exec Usp_Report_DailySubmission @PageNo  =1,
			@PageSize  =2000,
			@FilterBy  =0,
			@UserID  =0,  
			@ClientID  =null,
			@ActionID   = 3,
			@StartDate  ='2016-10-01',
			@EndDate  ='2016-12-31',
			@SearchBy = ''
			
*/
			@PageNo INT=1,
			@PageSize INT=20,
			@FilterBy int=0,
			@UserID int=0,  
			@ClientID int=0,
			@ActionID int = 0,
			@StartDate datetime=NULL,
			@EndDate datetime=NULL,
			@SearchBy varchar(1300)='""'
AS
BEGIN
	
	BEGIN TRY
	SET NOCOUNT on;

		IF (@SearchBy = '' OR @SearchBy IS NULL)
			BEGIN 
				SET @SearchBy = '""';
			END
		
		declare @cnt int = 1, @firstRecord int, @varRole int  = 0
		SET @firstRecord = (@pageNo - 1) * @pageSize  
		
		IF (@UserID IS NULL OR @UserID = '' OR @UserID = 0)
			BEGIN
				SET	@UserID = 0;
			END
		IF (@ClientID IS NULL OR @ClientID = '' OR @ClientID = 0)
			BEGIN
				SET	@ClientID = 0;
			END
		
		IF (@StartDate IS NULL)
			BEGIN
				SET @StartDate = GETDATE();
			END
			
		IF (@EndDate IS NULL)
			BEGIN
				SET @EndDate = GETDATE();
			END
	
	--Default filter set as TR/TL.	
		 
		SET @varRole = (SELECT roleid FROM UserMaster WHERE UserID = @UserID)
		IF @varRole = 8 or @varRole = 14
			BEGIN
				SET @FilterBy = 1
			END
		


	IF OBJECT_ID('tempdb..#TempSubmission') IS NOT NULL
		BEGIN
			DROP TABLE #TempSubmission 
		END
		CREATE TABLE #TempSubmission (
							RequirementID int
							,CandidateID int
							,ResumeID INT
							,MultipleSelectionID INT
							,UserID INT
							,SelectionID INT
							,ActionTakenDate DATETIME
							,ActionID INT)
							
							
		IF (@ActionID = 0 OR @ActionID is null)
			BEGIN
				--Select 'Action is zero'
					Insert into #TempSubmission
					SELECT   S.RequirementID
							,S.CandidateID 
							,SR.ResumeID
							,MS.MultipleSelectionID
							,MS.UserID
							,S.SelectionID
							--,MS.ActionTakenDate   
							,SU.SubmissionDate AS ActionTakenDate
							,AM.ActionID
 
						FROM
						  Selection S WITH (NOLOCK) 
							inner join SingleSelection SS WITH (NOLOCK)			ON ss.SelectionID=S.SelectionID
							inner join MultipleSelection MS WITH (NOLOCK)		ON S.SelectionID=Ms.SelectionID
							inner Join CandidateMaster CM WITH (NOLOCK)			ON S.CandidateID=CM.CandidateID
							inner join RequirementMaster RM  WITH (NOLOCK) 		ON S.RequirementID=RM.RequirementID	
							inner join JobTitleMaster JTM  WITH (NOLOCK)		ON JTM.JobTitleID=RM.JobTitleID
							inner join ClientMaster CMs WITH (NOLOCK)			ON cms.ClientID=RM.ClientID
							left join RequirementVMSManager RVM WITH (NOLOCK)	ON Rvm.RequirementID=RM.RequirementID
							left join ClientContactTxn CCT WITH (NOLOCK)		ON cct.ClientContactTxnID=rvm.ClientContactTxnID
							inner join ActionMaster AM WITH (NOLOCK)			ON SS.ActionID=AM.ActionID
							left join RequirementUserTxn RUT WITH (NOLOCK)		ON RUT.RequirementID=RM.RequirementID
							left join UserMaster RC WITH (NOLOCK)				ON RC.UserID=RUt.ResourceCoordinator
						 
							left JOIN dbo.ShortlistedMaster AS SM WITH (NOLOCK) ON SM.MultipleSelectionID = MS.MultipleSelectionID
							Left join SubmissionTXN ST  WITH(NOLOCK)			ON ST.MultipleSelectionID =MS.MultipleSelectionID
							LEFT JOIN  SubmissionMaster SbM  WITH(NOLOCK)		ON Sbm.SubmissionID = ST.SubmissionID
							Left join SubmissionResume SR  WITH(NOLOCK)			ON SR.ResumeID=SbM.ResumeID
							left outer join RequirementDates RD  WITH(NOLOCK) 	ON RD.RequirementID=S.RequirementID
							LEFT outer join SubmissionByUser SU  WITH(NOLOCK) 	ON SU.submissionId=SbM.SubmissionID --AND SU.IsSubmitted=1 
							LEFT OUTER JOIN InterviewTXN IT  WITH(NOLOCK) 		ON IT.MultipleSelectionID = MS.MultipleSelectionID
							LEFT OUTER JOIN InterviewMaster IM WITH(NOLOCK) 	ON IM.InterviewID = IT.InterviewID							
							WHERE 
							CAST( MS.ActionTakenDate AS DATE) 
								BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATE)
									AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATE)		
							AND SS.ActionID >= 3 and MS.ActionTaken = 3
							AND SbM.SubmissionStatus = 2
			END
		ELSE IF 	@ActionID > 8 
			BEGIN
				--Select 'Action is 8'
				Insert into #TempSubmission
					SELECT   S.RequirementID
							,S.CandidateID 
							,SR.ResumeID
							,MS.MultipleSelectionID
							,MS.UserID
							,S.SelectionID
							,SU.SubmissionDate AS ActionTakenDate
							--,MS.ActionTakenDate  
							,AM.ActionID
							--,AM.ActionName
							--,cm.FirstName
							--,cm.Email
						FROM
						  Selection S WITH (NOLOCK) 
							inner join SingleSelection SS WITH (NOLOCK)			ON ss.SelectionID=S.SelectionID
							inner join MultipleSelection MS WITH (NOLOCK)		ON S.SelectionID=Ms.SelectionID
							inner Join CandidateMaster CM WITH (NOLOCK)			ON S.CandidateID=CM.CandidateID
							inner join RequirementMaster RM  WITH (NOLOCK) 		ON S.RequirementID=RM.RequirementID	
							inner join JobTitleMaster JTM  WITH (NOLOCK)		ON JTM.JobTitleID=RM.JobTitleID
							inner join ClientMaster CMs WITH (NOLOCK)			ON cms.ClientID=RM.ClientID
							left join RequirementVMSManager RVM WITH (NOLOCK)	ON Rvm.RequirementID=RM.RequirementID
							left join ClientContactTxn CCT WITH (NOLOCK)		ON cct.ClientContactTxnID=rvm.ClientContactTxnID
							inner join ActionMaster AM WITH (NOLOCK)			ON SS.ActionID=AM.ActionID
							left join RequirementUserTxn RUT WITH (NOLOCK)		ON RUT.RequirementID=RM.RequirementID
							left join UserMaster RC WITH (NOLOCK)				ON RC.UserID=RUt.ResourceCoordinator
						 
							left JOIN dbo.ShortlistedMaster AS SM WITH (NOLOCK) ON SM.MultipleSelectionID = MS.MultipleSelectionID
							Left join SubmissionTXN ST  WITH(NOLOCK)			ON ST.MultipleSelectionID =MS.MultipleSelectionID
							LEFT JOIN  SubmissionMaster SbM  WITH(NOLOCK)		ON Sbm.SubmissionID = ST.SubmissionID
							Left join SubmissionResume SR  WITH(NOLOCK)			ON SR.ResumeID=SbM.ResumeID
							left outer join RequirementDates RD  WITH(NOLOCK) 	ON RD.RequirementID=S.RequirementID
							LEFT outer join SubmissionByUser SU  WITH(NOLOCK) 	ON SU.submissionId=SbM.SubmissionID --AND SU.IsSubmitted=1 
							WHERE 
							CAST( MS.ActionTakenDate AS DATE) 
								BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATE)
									AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATE)		
							AND SS.ActionID >=  @ActionID and MS.ActionTaken = @ActionID
			END 
		ELSE  IF 	@ActionID in (3,4,6) 
			BEGIN
				--Select 'Action is 3/4/6'
				Insert into #TempSubmission
					SELECT   S.RequirementID
							,S.CandidateID 
							,SR.ResumeID
							,MS.MultipleSelectionID
							,MS.UserID
							,S.SelectionID
							,SU.SubmissionDate as ActionTakenDate
							--,MS.ActionTakenDate  
							,AM.ActionID
							--,AM.ActionName
							--,cm.FirstName
							--,cm.Email
						FROM
						  Selection S WITH (NOLOCK) 
							inner join SingleSelection SS WITH (NOLOCK)			ON ss.SelectionID=S.SelectionID
							inner join MultipleSelection MS WITH (NOLOCK)		ON S.SelectionID=Ms.SelectionID
							inner Join CandidateMaster CM WITH (NOLOCK)			ON S.CandidateID=CM.CandidateID
							inner join RequirementMaster RM  WITH (NOLOCK) 		ON S.RequirementID=RM.RequirementID	
							inner join JobTitleMaster JTM  WITH (NOLOCK)		ON JTM.JobTitleID=RM.JobTitleID
							inner join ClientMaster CMs WITH (NOLOCK)			ON cms.ClientID=RM.ClientID
							left join RequirementVMSManager RVM WITH (NOLOCK)	ON Rvm.RequirementID=RM.RequirementID
							left join ClientContactTxn CCT WITH (NOLOCK)		ON cct.ClientContactTxnID=rvm.ClientContactTxnID
							inner join ActionMaster AM WITH (NOLOCK)			ON SS.ActionID=AM.ActionID
							left join RequirementUserTxn RUT WITH (NOLOCK)		ON RUT.RequirementID=RM.RequirementID
							left join UserMaster RC WITH (NOLOCK)				ON RC.UserID=RUt.ResourceCoordinator
						 
							left JOIN dbo.ShortlistedMaster AS SM WITH (NOLOCK) ON SM.MultipleSelectionID = MS.MultipleSelectionID
							Left join SubmissionTXN ST  WITH(NOLOCK)			ON ST.MultipleSelectionID =MS.MultipleSelectionID
							LEFT JOIN  SubmissionMaster SbM  WITH(NOLOCK)		ON Sbm.SubmissionID = ST.SubmissionID
							Left join SubmissionResume SR  WITH(NOLOCK)			ON SR.ResumeID=SbM.ResumeID
							left outer join RequirementDates RD  WITH(NOLOCK) 	ON RD.RequirementID=S.RequirementID
							LEFT outer join SubmissionByUser SU  WITH(NOLOCK) 	ON SU.submissionId=SbM.SubmissionID --AND SU.IsSubmitted=1 
							LEFT OUTER JOIN InterviewTXN IT  WITH(NOLOCK) 		ON IT.MultipleSelectionID = MS.MultipleSelectionID
							LEFT OUTER JOIN InterviewMaster IM WITH(NOLOCK) 	ON IM.InterviewID = IT.InterviewID
							WHERE   
								CAST( MS.ActionTakenDate AS DATE) 
								BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATE)
									AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATE)
							AND SS.ActionID >=  @ActionID and MS.ActionTaken = @ActionID
							and SS.ActionID not IN (8,9,10)
							AND ((SS.ActionID = 3 and SbM.SubmissionStatus = 2)
									OR  
								(SS.ActionID <> 3 and 1 = 1))
			END
		ELSE  IF 	@ActionID = 5
			BEGIN
				--Select 'Action is 5'
				Insert into #TempSubmission
					SELECT   S.RequirementID
							,S.CandidateID 
							,SR.ResumeID
							,MS.MultipleSelectionID
							,MS.UserID
							,S.SelectionID
							--,MS.ActionTakenDate  
							,SU.SubmissionDate AS ActionTakenDate
							,AM.ActionID
							--,AM.ActionName
							--,cm.FirstName
							--,cm.Email
						FROM
						  Selection S WITH (NOLOCK) 
							inner join SingleSelection SS WITH (NOLOCK)			ON ss.SelectionID=S.SelectionID
							inner join MultipleSelection MS WITH (NOLOCK)		ON S.SelectionID=Ms.SelectionID
							inner Join CandidateMaster CM WITH (NOLOCK)			ON S.CandidateID=CM.CandidateID
							inner join RequirementMaster RM  WITH (NOLOCK) 		ON S.RequirementID=RM.RequirementID	
							inner join JobTitleMaster JTM  WITH (NOLOCK)		ON JTM.JobTitleID=RM.JobTitleID
							inner join ClientMaster CMs WITH (NOLOCK)			ON cms.ClientID=RM.ClientID
							left join RequirementVMSManager RVM WITH (NOLOCK)	ON Rvm.RequirementID=RM.RequirementID
							left join ClientContactTxn CCT WITH (NOLOCK)		ON cct.ClientContactTxnID=rvm.ClientContactTxnID
							inner join ActionMaster AM WITH (NOLOCK)			ON SS.ActionID=AM.ActionID
							left join RequirementUserTxn RUT WITH (NOLOCK)		ON RUT.RequirementID=RM.RequirementID
							left join UserMaster RC WITH (NOLOCK)				ON RC.UserID=RUt.ResourceCoordinator
						 
							left JOIN dbo.ShortlistedMaster AS SM WITH (NOLOCK) ON SM.MultipleSelectionID = MS.MultipleSelectionID
							Left join SubmissionTXN ST  WITH(NOLOCK)			ON ST.MultipleSelectionID =MS.MultipleSelectionID
							LEFT JOIN  SubmissionMaster SbM  WITH(NOLOCK)		ON Sbm.SubmissionID = ST.SubmissionID
							Left join SubmissionResume SR  WITH(NOLOCK)			ON SR.ResumeID=SbM.ResumeID
							left outer join RequirementDates RD  WITH(NOLOCK) 	ON RD.RequirementID=S.RequirementID
							LEFT outer join SubmissionByUser SU  WITH(NOLOCK) 	ON SU.submissionId=SbM.SubmissionID --AND SU.IsSubmitted=1 
							LEFT OUTER JOIN InterviewTXN IT  WITH(NOLOCK) 		ON IT.MultipleSelectionID = MS.MultipleSelectionID
							LEFT OUTER JOIN InterviewMaster IM WITH(NOLOCK) 	ON IM.InterviewID = IT.InterviewID
							WHERE   
								CAST( IM.InterviewDateTime AS DATE) 
								BETWEEN  CAST(ISNULL(@StartDate, IM.InterviewDateTime) AS DATE)
									AND CAST(ISNULL(@EndDate, IM.InterviewDateTime) AS DATE) 
									
							AND SS.ActionID >=  5 and MS.ActionTaken = 5
							and SS.ActionID not IN (8,9,10)
						
			END	
		ELSE IF @ActionID = 7 
			BEGIN
				Insert into #TempSubmission
				Select  S.RequirementID
					,S.CandidateID 
					,SR.ResumeID
					,MS.MultipleSelectionID
								,MS.UserID
							,S.SelectionID
							--,MS.ActionTakenDate  
							,SU.SubmissionDate AS ActionTakenDate
							,AM.ActionID FROM dbo.Selection AS S WITH (NOLOCK)
				INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
				INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
				INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
				inner join UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID
				LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
				LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
							Left join SubmissionTXN ST  WITH(NOLOCK)			ON ST.MultipleSelectionID =MS.MultipleSelectionID
							LEFT JOIN  SubmissionMaster SbM  WITH(NOLOCK)		ON Sbm.SubmissionID = ST.SubmissionID
							Left join SubmissionResume SR  WITH(NOLOCK)			ON SR.ResumeID=SbM.ResumeID
							inner join ActionMaster AM WITH (NOLOCK)			ON SS.ActionID=AM.ActionID
							LEFT outer join SubmissionByUser SU  WITH(NOLOCK) 	ON SU.submissionId=SbM.SubmissionID --AND SU.IsSubmitted=1
				WHERE SS.ActionID = 7
					AND Ms.actionTaken = 7
					AND OAM.HiringStatusID = 2
					AND CAST( OAM.CreatedDate AS DATE) 
						BETWEEN  CAST(ISNULL(@StartDate, OAM.CreatedDate) AS DATE)
							AND CAST(ISNULL(@EndDate, OAM.CreatedDate) AS DATE)
					AND EPSD.EmploymentProjectStatusMasterID  in (1,3,10,11)		 				 
					 
			 UNION 
			SELECT   S.RequirementID
								,S.CandidateID 
								,SR.ResumeID
								,MS.MultipleSelectionID
								,MS.UserID
								,S.SelectionID
								--,MS.ActionTakenDate  
								,SU.SubmissionDate AS ActionTakenDate
								,AM.ActionID FROM dbo.Selection AS S WITH (NOLOCK)
					INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
					INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
					INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
					INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
					inner join UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID
								Left join SubmissionTXN ST  WITH(NOLOCK)			ON ST.MultipleSelectionID =MS.MultipleSelectionID
								LEFT JOIN  SubmissionMaster SbM  WITH(NOLOCK)		ON Sbm.SubmissionID = ST.SubmissionID
								Left join SubmissionResume SR  WITH(NOLOCK)			ON SR.ResumeID=SbM.ResumeID
								inner join ActionMaster AM WITH (NOLOCK)			ON SS.ActionID=AM.ActionID
								LEFT outer join SubmissionByUser SU  WITH(NOLOCK) 	ON SU.submissionId=SbM.SubmissionID --AND SU.IsSubmitted=1
					WHERE SS.ActionID = 7
						AND Ms.actionTaken = 7
						AND OAM.HiringStatusID = 1
						AND CAST( OAM.CreatedDate AS DATE) 
							BETWEEN  CAST(ISNULL(@StartDate, OAM.CreatedDate) AS DATE)
								AND CAST(ISNULL(@EndDate, OAM.CreatedDate) AS DATE)		
			END		
			
		
	--SELECT * FROM #TempSubmission order by RequirementID	
			
	 
			
		SELECT		
					SU.SubmissionID
					--,CASE WHEN  DBO.udf_SubmissionHours(RD.ReOpenDate,SU.SubmissionDate, RD.CreatedDate) /24 < 0 or ( DBO.udf_SubmissionHours(RD.ReOpenDate,SU.SubmissionDate, RD.CreatedDate)-(24 * ( DBO.udf_SubmissionHours(RD.ReOpenDate,SU.SubmissionDate, RD.CreatedDate)/24)))<0 THEN	
					--	'0'
					--ELSE
					--	ltrim(str( DBO.udf_SubmissionHours(RD.ReOpenDate,SU.SubmissionDate, RD.CreatedDate)/24 ))
					--END As 'Days'
					--,CASE WHEN  DBO.udf_SubmissionHours(RD.ReOpenDate,SU.SubmissionDate, RD.CreatedDate)/24 < 0 or ( DBO.udf_SubmissionHours(RD.ReOpenDate,SU.SubmissionDate, RD.CreatedDate)-(24 * ( DBO.udf_SubmissionHours(RD.ReOpenDate,SU.SubmissionDate, RD.CreatedDate)/24)))<0 THEN	
					--	'0'
					--ELSE
					--	ltrim(str( DBO.udf_SubmissionHours(RD.ReOpenDate,SU.SubmissionDate, RD.CreatedDate)-(24 * ( DBO.udf_SubmissionHours(RD.ReOpenDate,SU.SubmissionDate, RD.CreatedDate)/24))))
					--END As 'Hours'
					
					--,DBO.udf_SubmissionHours(RD.ReOpenDate,SU.SubmissionDate, RD.CreatedDate,'D') As 'Days1'
					--,DBO.udf_SubmissionHours(RD.ReOpenDate,SU.SubmissionDate, RD.CreatedDate,'H') As 'Hours1'
					,Case When @ActionID = 3 then
							DBO.udf_SubmissionHours(ISNULL(RD.ReOpenDate, RD.CreatedDate) ,ISNULL(SU.SubmissionDate,Ms.ActionTakenDate), RD.CreatedDate,'D') 
						ELSE	
							DBO.udf_SubmissionHours(ISNULL(RD.ReOpenDate, RD.CreatedDate),Ms.ActionTakenDate, RD.CreatedDate,'D') END As 'Days'
							
					,CASE WHEN @ActionID = 3 then
							DBO.udf_SubmissionHours(ISNULL(RD.ReOpenDate, RD.CreatedDate),ISNULL(SU.SubmissionDate,Ms.ActionTakenDate), RD.CreatedDate,'H') 
						ELSE		
							DBO.udf_SubmissionHours(ISNULL(RD.ReOpenDate, RD.CreatedDate),Ms.ActionTakenDate, RD.CreatedDate,'H') END As 'Hours'
					,SM.BillRateFromClient
					,SM.PayRateToCandidate
					,isnull(SC.SubmissionComment,'--') as SubmissionComment
					--,isnull(SAMC.AccountManagerComment,
					--(
					--	  SELECT TOP 1 IDS.IntensityComment
					--	  FROM IntensityDetailSelection IDS WITH (NOLOCK) 
					--	  WHERE S.SelectionID = IDS.SelectionID  and ResumeStatus = 3
					--   )
					--)as AccountManagerComment
					,isnull(isnull(
					(Select STUFF((
						  SELECT ', ' +Concat(UM.DisplayUserName,' | Reviewed Date:',IDS.CommentDate, ', Comment: ',  IDS.IntensityComment) 
						  FROM IntensityDetailSelection IDS WITH (NOLOCK) INNER JOIN USERMASTER UM WITH(NOLOCK) ON  UM.Userid = IDS.UserID 
						  WHERE S.SelectionID = IDS.SelectionID  and UM.RoleID = 2 and IDS.IntensityComment IS NOT NULL FOR XML PATH('')),1,1,'')
					   ),  SAMC.AccountManagerComment
					),'--')as AccountManagerComment
					,TS.ActionTakenDate
					,isnull(TS.ResumeID,0)as ResumeID
					,CM.ClientName
					,RM.RequirementCode
					,RM.RequirementOpenDate
					,RD.ReOpenDate
					,Location=isnull(AMs.Address1,'')+','+CMa.CityName +','+SMa.StateShortName +','+ZM.ZIPCode
					,JTM.JobTitleText
					--,RecruiterName =RCname.DisplayUserName
					,RecruiterName  = (SELECT TOP 1 um.DisplayUserName from MultipleSelection	mss  WITH (NOLOCK)
								INNER JOIN UserMaster UM  WITH (NOLOCK) on  mss.UserID=um.UserID  
								WHERE Mss.SelectionID= S.SelectionID and mss.ActionTaken = 3)
					,AccountManagerName=ACname.DisplayUserName
					,CurrentStatus=AM.ActionName
					,VMSManager=CCT.ClientContactName
					,CandidateName=ISNULL(nullif(CONCAT(CC.FirstName,' ',NULLIF(CONCAT(CC.LastName,' '),' ')),''),CC.EMAIL)
					,CC.CandidateID
					,RM.RequirementID
					,TS.UserID
					,CreatedDate=convert(varchar(12),rm.CreatedDate,101)
					--,Owners=stuff((Select ', '+  UM.DisplayUserName from RequirementAssignTxn RAS WITH (NOLOCK) 
					--	INNER JOIN UserMaster UM WITH (NOLOCK) on UM.UserID=RAS.USERID 
					--		WHERE ras.IsRequirementAssignedActive=1 AND  RAS.RequirementID = RM.RequirementID for XML Path('')),1,1,'')
					,COUNT(0) OVER() AS TotalCount 
					,Owners =( 
									CASE When @ActionID in (3,4,5,6,7) then
										(SELECT TOP 1 um.DisplayUserName 
											FROM MultipleSelection ms  WITH (NOLOCK)
												INNER JOIN UserMaster UM  WITH (NOLOCK) ON  ms.UserID=um.UserID 
											WHERE SelectionID = S.SelectionID and ms.ActionTaken=3)
                                    ELSE 
										(SELECT TOP 1 um.DisplayUserName 
											FROM  UserMaster UM  WITH (NOLOCK)  
											WHERE Um.UserID = TS.UserID)
									END
                                    )
					   ,CMa.CityName
					   ,SMa.StateName
					   ,ZM.ZIPCode
					   ,CTM.CategoryName
					   ,(Convert(decimal(8,2),(isnull(SM.BillRateFromClient, 0) - isnull(SM.PayRateToCandidate, 0)) / Case WHEN CAST(SM. PayRateToCandidate AS decimal(8,2)) = 0.00 Then 1 ELSE isnull(SM.PayRateToCandidate, 1) END)) * 100  AS MarkUp
					   ,(Convert(decimal(8,2),(isnull(SM.BillRateFromClient, 0) - isnull(SM.PayRateToCandidate, 0)) / Case WHEN CAST(SM.BillRateFromClient AS decimal(8,2)) = 0.00 Then 1 ELSE  isnull(SM.BillRateFromClient, 1) END)) * 100 AS GrossMargin	 
					 from #TempSubmission TS 
						INNER JOIN SingleSelection S WITH(NOLOCK)					ON S.SelectionID = TS.SelectionID
						INNER JOIN MultipleSelection MS WITH(NOLOCK)				ON  MS.MultipleSelectionID = TS.MultipleSelectionID
																						And MS.SelectionID = Ts.SelectionID and MS.SelectionID = S.SelectionID
																								
						inner join CandidateMaster CC  WITH(NOLOCK)					on CC.CandidateID=TS.CandidateID
						inner join ActionMaster AM  WITH(NOLOCK)					on AM.ActionID = TS.ActionID
						inner join RequirementMaster RM  WITH(NOLOCK)				on RM.RequirementID=TS.RequirementID
						Left Join  CategoryMaster CTM WITH(NOLOCK)					ON RM.CategoryID = CTM.CategoryID
						
						Left join JobTitleMaster JTM  WITH(NOLOCK)					on JTM.JobTitleID=RM.JobTitleID
						LEFT join ClientMaster CM  WITH(NOLOCK)						on CM.ClientID=RM.ClientID
						INNER join RequirementUserTxn RUT  WITH(NOLOCK)				on RUT.RequirementID=RM.RequirementID
						left join UserMaster RCName  WITH(NOLOCK)					on RCName.UserID=RUT.ResourceCoordinator
						left join UserMaster ACname  WITH(NOLOCK)					on ACname.UserID=RUT.AccountManager
					
						left JOIN SubmissionTXN ST  WITH(NOLOCK)					ON ST.MultipleSelectionID = MS.MultipleSelectionID
						Left JOIN SubmissionMaster SM  WITH(NOLOCK)					on ST.SubmissionID = Sm.SubmissionID
						left join SubmissionComment SC  WITH(NOLOCK)				on SC.SubmissionID=SM.SubmissionID
						left join SubmissionAccountManagerComment SAMC  WITH(NOLOCK)on SAMC.SubmissionID=SM.SubmissionID
						
						
						left join RequirementVMSManager RVM  WITH(NOLOCK)			on RVM.RequirementID=RM.RequirementID
						left join ClientContactTxn CCT  WITH(NOLOCK)				on CCT.ClientContactTxnID=RVM.ClientContactTxnID
						left join RequirementLocation RL  WITH(NOLOCK)				on RL.RequirementID=RM.RequirementID
						
						left join AddressMaster AMS  WITH(NOLOCK)					on AMS.AddressID=RL.AddressID
						left join ZIPCodeMaster ZM  WITH(NOLOCK)					on ZM.ZIPCodeID=AMS.ZIPCodeID
						left join CityMaster CMa  WITH(NOLOCK)						on CMa.CityID=ZM.CityID
						left join StateMaster SMa  WITH(NOLOCK)						on SMa.StateID=Cma.StateID
						left join RequirementDates RD  WITH(NOLOCK)					on RD.RequirementID=RM.RequirementID						
						LEFT join SubmissionByUser SU  WITH(NOLOCK)					on SU.submissionId=SM.SubmissionID 
						Where 
							( 
									(@FilterBy not in(1,2,3) and 1=1)
								OR	
									(@FilterBy = 1 AND 
													(
														(@UserID = 0 and 1 = 1)
															OR
														(@UserID <> 0 and ts.UserID = @UserID )
													)
									)
								OR 
									(@FilterBy = 3 AND 
												(
													(@ClientID = 0 AND 1 = 1)
														OR
													(@ClientID <> 0 AND RM.ClientID = @ClientID)
												)
									)
								OR
									(@FilterBy = 2 AND
												(
													(@UserID = 0 AND 1 = 1)
														OR
													(@UserID <> 0 AND RUT.AccountManager = @UserID)	
												)
									)	
								
								)
								AND
								(
								(	@SearchBy <> '""' 
									AND 
										(											
											CONTAINS((CC.FirstName,
														CC.LastName,
														CC.Email,
														CC.Home,
														CC.Work,
														CC.Mobile
														),@SearchBy)
											OR EXISTS						
											(Select 1 from CandidateResume CR WITH (NOLOCK) 
												LEFT JOIN ResumeSkills RS WITH(NOLOCK)	
													ON RS.ResumeID = CR.ResumeID
												LEFT JOIN SkillDetail SD WITH(NOLOCK)
													ON SD.SkillsID = RS.SkillsID
												LEFT JOIN SkillMaster SM WITH(NOLOCK)
													ON 	SM.SkillID = SD.SkillID
													WHERE CONTAINS(SkillName, @SearchBy)
													and CR.CandidateID = CC.CandidateID)
											OR
											CONTAINS((RM.RequirementCode
														),@SearchBy)
											OR
											CONTAINS((JTM.JobTitleText
														),@SearchBy)
											OR
											CONTAINS((ZM.ZIPCode
														),@SearchBy)
											OR
											CONTAINS((CMa.CityName
														),@SearchBy)
											OR
											CONTAINS((SMa.StateName
														),@SearchBy)
										)
								)
								OR (@SearchBy = '""'OR @SearchBy IS NULL AND 1=1)
								)								
					Order by TS.RequirementID 
					OFFSET @firstRecord Rows
						Fetch NEXT @PageSize Rows Only Option (recompile);								
			
	 

	SET NOCOUNT OFF;
	
	END TRY
	BEGIN CATCH
		 
		EXEC uspErrorHandling
	END CATCH;
END

GO

