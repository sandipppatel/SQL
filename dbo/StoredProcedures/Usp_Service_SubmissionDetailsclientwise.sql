


CREATE PROCEDURE [dbo].[Usp_Service_SubmissionDetailsclientwise]
/*
	Author		: Shailesh Desai
	Created On	: 23/08/2017
	Decription	: Get weekly Submittion Details for service ...	
			
*/
			@ActionID int = 3,
			@StartDate datetime=Null,
			@EndDate datetime=Null	

AS
BEGIN
	
	BEGIN TRY
	SET NOCOUNT on;

		IF (@StartDate IS NULL)
			BEGIN
				SET @StartDate = GETDATE()-7;
			END
			
		IF (@EndDate IS NULL)
			BEGIN
				SET @EndDate = GETDATE()-3;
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
			
	Insert into #TempSubmission
	SELECT   S.RequirementID
							,S.CandidateID 
							,SR.ResumeID
							,MS.MultipleSelectionID
							,MS.UserID
							,S.SelectionID
							,SU.SubmissionDate as ActionTakenDate							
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
							AND SS.ActionID >=  @ActionID 
							and MS.ActionTaken = @ActionID							
							AND SbM.SubmissionStatus = 2
							AND RM.ClientID IN(87)


				SELECT	
					--SU.SubmissionID					
					--,Case When @ActionID = 3 then
					--		DBO.udf_SubmissionHours(ISNULL(RD.ReOpenDate, RD.CreatedDate) ,ISNULL(SU.SubmissionDate,Ms.ActionTakenDate), RD.CreatedDate,'D') 
					--	ELSE	
					--		DBO.udf_SubmissionHours(ISNULL(RD.ReOpenDate, RD.CreatedDate),Ms.ActionTakenDate, RD.CreatedDate,'D') END As 'Days'
							
					--,CASE WHEN @ActionID = 3 then
					--		DBO.udf_SubmissionHours(ISNULL(RD.ReOpenDate, RD.CreatedDate),ISNULL(SU.SubmissionDate,Ms.ActionTakenDate), RD.CreatedDate,'H') 
					--	ELSE		
					--		DBO.udf_SubmissionHours(ISNULL(RD.ReOpenDate, RD.CreatedDate),Ms.ActionTakenDate, RD.CreatedDate,'H') END As 'Hours'
					--,
					CandidateName=ISNULL(nullif(CONCAT(CC.FirstName,' ',NULLIF(CONCAT(CC.LastName,' '),' ')),''),CC.EMAIL),
					RM.RequirementCode,
					JTM.JobTitleText,
					CM.ClientName,
					SM.BillRateFromClient,
					SM.PayRateToCandidate,
					--isnull(SC.SubmissionComment,'--') as SubmissionComment,
					--isnull(SAMC.AccountManagerComment,'--')as AccountManagerComment,
					TS.ActionTakenDate,
					--isnull(TS.ResumeID,0)as ResumeID,										
					--RM.RequirementOpenDate,
					--RD.ReOpenDate,	
					RecruiterName  = (SELECT TOP 1 um.DisplayUserName from MultipleSelection	mss  WITH (NOLOCK)
								INNER JOIN UserMaster UM  WITH (NOLOCK) on  mss.UserID=um.UserID  
								WHERE Mss.SelectionID= S.SelectionID and mss.ActionTaken = 3),
					AccountManagerName=ACname.DisplayUserName,
					CurrentStatus=AM.ActionName,
					--VMSManager=CCT.ClientContactName,					
					CC.CandidateID,
					RM.RequirementID,
					--TS.UserID,
					--CreatedDate=convert(varchar(12),rm.CreatedDate,101),				
					--,COUNT(0) OVER() AS TotalCount 
					Owners =( 
									CASE When 3 in (3,4,5,6,7) then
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
					   --CMa.CityName,
					   --SMa.StateName,
					   --ZM.ZIPCode,
					   --CTM.CategoryName	 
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
						
						WHERE RM.ClientID<>110
															
					Order by TS.RequirementID							
			
	 

	SET NOCOUNT OFF;
	
	END TRY
	BEGIN CATCH
		 
		EXEC uspErrorHandling
	END CATCH;
END

GO

