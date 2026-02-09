CREATE PROCEDURE  [Beta_usp_Report_ResponseRateVsHitRate] 
/*
	Author		:	Sandip Patel and Haresh Kyada
	Update date	:	11/06/2020
	Description	:	Get Hired Candidate submission statistics summary...................
 	Parameters	:	Exec [Beta_usp_Report_ResponseRateVsHitRate]   1,5000,null,3,N'2020-01-01',N'2020-12-31',1081,null,1
	
Declare
*/
@PageNo INT = 1
,@PageSize INT = 20
,@ClientIDs VARCHAR(2000)=NULL
,@ActionID INT = 3
,@StartDate DATETIME =   '2018-01-01'
,@EndDate DATETIME =   '2018-12-31'
,@UserID INT = 0
,@SearchBy VARCHAR(100)='""'
,@CompanyID TINYINT= 1
,@LogInUserID INT=0

AS       
BEGIN          
	BEGIN          
	BEGIN TRY
		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @IsClient INT=0
		DECLARE @Inhouse INT =0
		DECLARE @InHouseClientID INT=110
		
		SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK) 
			inner join UserPermission UM WITH(NOLOCK)
				ON UM.PermissionID=P.PermissionID 
		WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LogInUserID

		IF (@ClientIDs IS NOT NULL OR @ClientIDs <> '')
			BEGIN
				SET	@IsClient = 1;
			END
		 select 
			CM.ClientName
			,CC.CandidateID
			,RM.RequirementID
			,RM.RequirementCode
			,RequirementOpenDate = CONVERT(VARCHAR(10),RM.RequirementOpenDate,101)		
			,RAD.CityName
			,RAD.StateName
			--,RAD.ZIPCode
			--,RAD.BaseAddress
			,JTM.JobTitleText			
			,CTM.CategoryName
			--,CCT.ClientContactName			
			
			,CandidateName=ISNULL(NULLIF(CONCAT(CC.FirstName,' ',NULLIF(CONCAT(CC.LastName,' '),' ')),''),CC.EMAIL)
			
			--,RD.ReOpenDate
			--,rm.CreatedDate

			,
			CASE WHEN RD.ReOpenDate > ISNULL(SU.SubmissionDate,SMUL.ActionTakenDate) then 
			Concat( CONVERT(VARCHAR(26),  RD.CreatedDate,101),' ',
 lTRIM(SUBSTRING(CONVERT(VARCHAR(26),RD.CreatedDate,100),12,8))) 
			 ELSE 
				Concat( CONVERT(VARCHAR(26),ISNULL(RD.ReOpenDate, RD.CreatedDate),101),' ',
 lTRIM(SUBSTRING(CONVERT(VARCHAR(26),ISNULL(RD.ReOpenDate, RD.CreatedDate)	,100),12,8))) END
			 as 'JobCreatedDate' 

			, Concat( CONVERT(VARCHAR(26),ISNULL(SU.SubmissionDate,SMUL.ActionTakenDate),101),' ',
 lTRIM(SUBSTRING(CONVERT(VARCHAR(26),ISNULL(SU.SubmissionDate,SMUL.ActionTakenDate)	,100),12,8))) as 'SubmissionDate'
			
			--,CASE WHEN 3 = 3 THEN 
			--	DBO.udf_SubmissionHours(ISNULL(RD.ReOpenDate, RD.CreatedDate) ,ISNULL(SU.SubmissionDate,SMUL.ActionTakenDate), RD.CreatedDate,'D') 
			--ELSE	
			--	DBO.udf_SubmissionHours(ISNULL(RD.ReOpenDate, RD.CreatedDate),ISNULL(SU.SubmissionDate,SMUL.ActionTakenDate), RD.CreatedDate,'D') 
			--END As 'Submission Days'
			,
			CASE WHEN ISNULL(RD.ReOpenDate, RD.CreatedDate) < ISNULL(SU.SubmissionDate,SMUL.ActionTakenDate) then 
				    CASE  WHEN RD.ReOpenDate > ISNULL(SU.SubmissionDate,SMUL.ActionTakenDate) THEN 
					   DATEDIFF(HOUR, RD.CreatedDate, ISNULL(SU.SubmissionDate,SMUL.ActionTakenDate))
					  ELSE 
					   DATEDIFF(HOUR, ISNULL(RD.ReOpenDate, RD.CreatedDate), ISNULL(SU.SubmissionDate,SMUL.ActionTakenDate))
				    END
				WHEN ISNULL(RD.ReOpenDate, RD.CreatedDate) > ISNULL(SU.SubmissionDate,SMUL.ActionTakenDate) THEN 
				DATEDIFF(HOUR, RD.CreatedDate, ISNULL(SU.SubmissionDate,SMUL.ActionTakenDate))
			 END As 'SubmissionResponseTime'

			--,CASE WHEN DATEDIFF(DAY,ISNULL(RD.ReOpenDate, RD.CreatedDate),ISNULL(SU.SubmissionDate,SMUL.ActionTakenDate)) < 0 THEN
			--		   [dbo].[udf_GetWorkingHours] ( RD.CreatedDate, ISNULL(SU.SubmissionDate,SMUL.ActionTakenDate),'')
			-- ELSE
			--	  CASE WHEN RD.ReOpenDate> ISNULL(SU.SubmissionDate,SMUL.ActionTakenDate) THEN 
			--		   [dbo].[udf_GetWorkingHours] ( RD.CreatedDate, ISNULL(SU.SubmissionDate,SMUL.ActionTakenDate),'')
			--	  ELSE 
			--		   [dbo].[udf_GetWorkingHours] (ISNULL(RD.ReOpenDate, RD.CreatedDate), ISNULL(SU.SubmissionDate,SMUL.ActionTakenDate),'')
			--	  END   
 		--	 END [Submission Working Hours]


			--,DBO.udf_SubmissionHours(SMUL.ActionTakenDate,case when SMUL.ActionTakenDate>IM.InterviewDateTime
			-- then MULInter.ActionTakenDate else IM.InterviewDateTime end, SMUL.ActionTakenDate,'D') 
			--'Interview Days'
			
			-- ,SMUL.ActionTakenDate AS SActiondate
			-- ,IM.InterviewDateTime
			-- ,MULInter.ActionTakenDate InvActiondate
			-- ,case when SMUL.ActionTakenDate>IM.InterviewDateTime
			-- then MULInter.ActionTakenDate else IM.InterviewDateTime end AS InvDate
			,DATEDIFF(Hour,
			CASE WHEN SU.SubmissionDate>IM.InterviewDateTime THEN SMUL.ActionTakenDate ELSE SU.SubmissionDate END,
			 case when ISNULL(SU.SubmissionDate,SMUL.ActionTakenDate)>IM.InterviewDateTime
			 then MULInter.ActionTakenDate else IM.InterviewDateTime end)
			 AS 'InterviewResponseTime'

			 --,[dbo].[udf_GetWorkingHours] ( SMUL.ActionTakenDate, case when SMUL.ActionTakenDate>IM.InterviewDateTime
				--then MULInter.ActionTakenDate else IM.InterviewDateTime end,'') AS [Interview Working Hours]

			 --,isnull(IM.InterviewDateTime,isnull(MULInter.ActionTakenDate,SMUL.ActionTakenDate)) as interviewdate
			 --,ormi.OfferReceivedStartDate
			-- ,DBO.udf_SubmissionHours(isnull(IM.InterviewDateTime,isnull(MULInter.ActionTakenDate,SMUL.ActionTakenDate)),case when SMUL.ActionTakenDate>isnull(ormi.OfferReceivedStartDate,MULOffer.ActionTakenDate)
			-- then MULOffer.ActionTakenDate else ormi.OfferReceivedStartDate end, SMUL.ActionTakenDate,'D')  
			--'Offer Days'
			
			--,DBO.udf_SubmissionHours(isnull(IM.InterviewDateTime,isnull(MULInter.ActionTakenDate,SMUL.ActionTakenDate)),case when SMUL.ActionTakenDate>isnull(ormi.OfferReceivedStartDate,MULOffer.ActionTakenDate)
			-- then MULOffer.ActionTakenDate else ormi.OfferReceivedStartDate end, SMUL.ActionTakenDate,'H') 
			-- 'Offer Hours'

			,DATEDIFF(Hour,isnull(IM.InterviewDateTime,isnull(MULInter.ActionTakenDate,SMUL.ActionTakenDate)),case when SMUL.ActionTakenDate>isnull(ormi.OfferReceivedStartDate,MULOffer.ActionTakenDate)
			 then MULOffer.ActionTakenDate else ormi.OfferReceivedStartDate end) 
			 AS 'OfferResposneTime'


			 --,[dbo].[udf_GetWorkingHours] ( isnull(IM.InterviewDateTime,isnull(MULInter.ActionTakenDate,SMUL.ActionTakenDate)), case when SMUL.ActionTakenDate>isnull(ormi.OfferReceivedStartDate,MULOffer.ActionTakenDate)
			 --then MULOffer.ActionTakenDate else ormi.OfferReceivedStartDate end,'') AS [Offer Working Hours]

			,SM.BillRateFromClient
			,SM.PayRateToCandidate
				

			,RecruiterName =Recruiter.DisplayUserName
			,AccountManagerName=ACname.DisplayUserName
			,ServiceDeliveryManager = SDMname.DisplayUserName
			--,BDM = BDMUM.DisplayUserName
			--,CurrentStatus=AM.ActionName
			
			--,Owners=UOwn.DisplayUserName
			,RM.JobTypeID as JobTypeID
			
              FROM dbo.Selection AS S WITH (NOLOCK)
				INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
				INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID				
 				INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
				inner join UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID
				INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
				LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				LEFT JOIN Employment E  WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				
				
				inner join MultipleSelection SMUL on SMUL.SelectionID=MS.SelectionID and SMUL.ActionTaken=3
				
				left join MultipleSelection MULInter on MULInter.SelectionID=SMUL.SelectionID and MULInter.ActionTaken=5
				left JOIN dbo.InterviewTXN AS IT WITH (NOLOCK) ON IT.MultipleSelectionID = MULInter.MultipleSelectionID
				left JOIN dbo.InterviewMaster AS IM WITH (NOLOCK) ON IT.InterviewID= IM.InterviewID

				left join MultipleSelection MULOffer on MULOffer.SelectionID=SMUL.SelectionID and MULOffer.ActionTaken=6
				left join offerreceivedTxn orm on orm.MultipleSelectionID=MULOffer.MultipleSelectionID
				left join offerreceivedmaster orms on orms.OfferReceivedID=orm.OfferReceivedID
				left join OfferReceivedInformation ormi on ormi.OfferReceivedID=orm.OfferReceivedID

				LEFT JOIN UserMaster UOwn WITH(NOLOCK)
					ON UOwn.UserID=SMUL.UserID

				LEFT JOIN SubmissionTXN ST WITH(NOLOCK)
					ON ST.MultipleSelectionID =SMUL.MultipleSelectionID
				LEFT JOIN  SubmissionMaster SM WITH(NOLOCK)
					ON SM.SubmissionID = ST.SubmissionID
				LEFT JOIN  SubmissionComment SC WITH(NOLOCK)
					ON SC.SubmissionID = ST.SubmissionID
				LEFT JOIN SubmissionResume SR  WITH(NOLOCK)
					ON SR.ResumeID=SM.ResumeID
				LEFT JOIN SubmissionByUser SU WITH(NOLOCK)
					ON SU.submissionId=SM.SubmissionID 
				LEFT JOIN UserMaster Recruiter WITH(NOLOCK)
					ON Recruiter.UserID=SU.UserId

				INNER JOIN CandidateMaster CC WITH(NOLOCK)
					ON CC.CandidateID=S.CandidateID
				
				INNER JOIN ActionMaster AM WITH(NOLOCK)
					ON AM.ActionID = Ss.ActionID
				
				INNER JOIN RequirementMaster RM WITH(NOLOCK)
					ON RM.RequirementID=s.RequirementID
				LEFT JOIN CategoryMaster CTM WITH(NOLOCK)
					ON RM.CategoryID = CTM.CategoryID
				LEFT JOIN JobTitleMaster JTM WITH(NOLOCK)
					ON JTM.JobTitleID=RM.JobTitleID
				LEFT JOIN ClientMaster CM WITH(NOLOCK)
					ON CM.ClientID=RM.ClientID
				LEFT JOIN RequirementUserTxn RUT WITH(NOLOCK)
					ON RUT.RequirementID=RM.RequirementID
				LEFT JOIN UserMaster ACname WITH(NOLOCK)
					ON ACname.UserID=RUT.AccountManager
				LEFT JOIN UserMaster SDMname WITH(NOLOCK)
					ON SDMname.UserID=RUT.SDMID
				LEFT JOIN RequirementBusinessDevelopmentManagerUserTxn RBDM WITH(NOLOCK)
					 ON RBDM.RequirementID = RM.RequirementID
				LEFT JOIN UserMaster BDMUM WITH(NOLOCK)
					 ON BDMUM.UserID = RBDM.BDMUserID
				LEFT JOIN RequirementVMSManager RVM WITH(NOLOCK)
					ON RVM.RequirementID=RM.RequirementID
				LEFT JOIN ClientContactTxn CCT WITH(NOLOCK)
					ON CCT.ClientContactTxnID=RVM.ClientContactTxnID
				LEFT JOIN RequirementLocation RL WITH(NOLOCK)
					ON RL.RequirementID=RM.RequirementID
				LEFT JOIN Beta_vw_AddressDetail RAD WITH(NOLOCK)
					ON RAD.AddressID=RL.AddressID
				LEFT JOIN RequirementDates RD WITH(NOLOCK)
					ON RD.RequirementID=RM.RequirementID		


					WHERE 
					((@Inhouse>0 AND 1=1)
									OR( @Inhouse=0 AND 
								(RM.ClientID<>@InHouseClientID
								OR (RM.RequirementID IN (
								(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)
								))))
					AND SS.CompanyID=@CompanyID
					AND SS.ActionID = 7
					AND Ms.actionTaken = 7
					AND OAM.HiringStatusID = 2
					AND isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) BETWEEN  @startDate AND @enddate
					AND RM.ClientID <> 110
					AND ((@IsClient=0 AND 1 = 1) 
						OR (@IsClient = 1 AND RM.ClientID in ( SELECT data FROM DBO.Split(@ClientIDs, ','))))
					

		SET NOCOUNT OFF
	END TRY       
	BEGIN CATCH
			EXEC uspErrorHandling
	END CATCH;
END
	
	
	
END

GO

