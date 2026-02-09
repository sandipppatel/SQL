CREATE PROCEDURE [Beta_Usp_Portal_Usage_Report]
/*
Author		: Shailesh Desai
Created On	: 06/Oct/2020
Description	: Submission Level Portal usages report 
Date : 07-13-2017
DESC : Added 11 to 18 portalID count
EXEC Beta_Usp_Portal_Usage_Report '07/01/2021','09/30/2021',null,1,250,0,null,1,1081
*/
	@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@ClientID INT=NULL
	,@PageNo INT=1
	,@PageSize INT=10
	,@IsFreshCount Bit=0 --default true for count fresh resume 
	,@PortalNameIDs VARCHAR(2000)=NULL
	,@CompanyID TINYINT=0
	,@LogInUserID INT=0

AS
BEGIN
	BEGIN TRY
		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

		DECLARE @Inhouse INT =0
		DECLARE @InHouseClientID INT=110
		
		SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK) 
			inner join UserPermission UM WITH(NOLOCK)
				ON UM.PermissionID=P.PermissionID 
		WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LogInUserID


		DECLARE @firstRecord INT
		SET @firstRecord = (@pageNo - 1) * @pageSize
		IF @StartDate IS NULL
		BEGIN
			SET @StartDate =DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))
		END

		IF @EndDate IS NULL
		BEGIN
			SET @EndDate = GETDATE()
		END;

		SET @EndDate= CAST(@EndDate AS DATE)
		SET @EndDate=DATEADD(ms, 86399997,@EndDate)

		IF @ClientID=0
		BEGIN
			SET @ClientID=null
		END;
		declare @FreshCount int =null
		if(@IsFreshCount=1)
			BEGIN
				SET @FreshCount=1
			END
		IF @PortalNameIDs=''
			BEGIN
				SET @PortalNameIDs=NULL
			END
		
		
		CREATE Table #tmpReqID(RequirementID int
			,CreatedDate datetime
			,SubmissionStatus int
			,CandidateID int
			,PortalNameID int 
			,IsShortlisted int
			,IsInterview int 
			,IsOfferAccepted int
			,ActionTaken int
			,ActionID int 
			,HiringStatusID int 
			,ClientID int 
			,IsHired int
			,IsFreshCount int
			)

			insert into #tmpReqID(RequirementID,CreatedDate
			,SubmissionStatus 
			,CandidateID 
			,PortalNameID 
			,IsShortlisted
			,IsInterview 
			,IsOfferAccepted 
			,ActionTaken 
			,ActionID 
			,HiringStatusID 
			,ClientID 
			,IsHired 
			,IsFreshCount)
			 SELECT   
				rm.RequirementID
			    ,ActionTakenDate as CreatedDate
				,sm.SubmissionStatus
				,S.CandidateID
				,PortalNameID
				,IsShortlisted=CASE WHEN SS.ActionID >= 4 AND Ms.ActionTaken=4  AND SS.ActionID NOT IN (8,9,10) AND Ms.ActionTaken NOT IN (8,9,10) THEN 1 ELSE 0 END
				,IsInterview=CASE WHEN MS.ActionTaken=5 AND IM.InterviewID>0 AND (MS.ActionTaken NOT IN (8,9,10))
						AND MS.ActionTakenDate	BETWEEN  @StartDate AND @EndDate THEN 1 ELSE 0 END				
				,IsOfferAccepted=CASE WHEN SS.ActionID = 7 AND Ms.actionTaken = 7 AND OAM.HiringStatusID = 1 AND OAM.CreatedDate BETWEEN  @StartDate AND @EndDate
					THEN 1 ELSE 0 END
				,Ms.ActionTaken
				,Ss.ActionID
				,OAM.HiringStatusID				
				,RM.ClientID 
				,IsHired= 0				
				,IsFreshCount = CASE WHEN @IsFreshCount=1 AND cp.CreatedDate>rm.CreatedDate THEN 
					1
				WHEN EXISTS (SELECT 1 FROM CandidateFlag Where FlagID = 12 and CandidateID = s.CandidateID) THEN 
					3
				ELSE 
					CASE WHEN cp.PortalID is not null AND cp.CreatedDate>rm.CreatedDate  THEN 
						2						 
					ELSE	 
						0
					END
				 END	
			
			FROM dbo.MultipleSelection AS MS WITH (NOLOCK) 
				left JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID								
				INNER JOIN dbo.Selection AS S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
				INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
				LEFT JOIN dbo.InterviewTXN AS IT WITH (NOLOCK) ON IT.MultipleSelectionID = MS.MultipleSelectionID
				LEFT JOIN dbo.InterviewMaster AS IM WITH (NOLOCK) ON IT.InterviewID= IM.InterviewID
				left JOIN RequirementMaster RM WITH(NOLOCK) ON S.RequirementID=RM.RequirementID				
				left JOIN ClientMaster CLIENT WITH(NOLOCK) ON RM.ClientID=CLIENT.ClientID			

				LEFT JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
				LEFT JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
				
				LEFT OUTER JOIN CandidateMaster CM WITH(NOLOCK) ON cm.CandidateID=s.CandidateID
				LEFT OUTER  JOIN CandidatePortal CP WITH(NOLOCK)ON CP.CandidateID=CM.CandidateID								
				LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK)  ON MS.MultipleSelectionID = OAT.MultipleSelectionID
				LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
				LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON OAM.HiringStatusID = HSM.HiringStatusID
				LEFT JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
				LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				LEFT JOIN Employment E  WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				WHERE Ms.CompanyID=@CompanyID
					AND MS.ActionTaken>=1
					AND MS.ActionTakenDate	BETWEEN  @StartDate AND @EndDate
				AND ((@PortalNameIDs IS NULL AND 1=1) OR (@PortalNameIDs IS NOT NULL AND CP.PortalNameID IN (SELECT data FROM DBO.Split(@PortalNameIDs, ','))))
		
		insert into #tmpReqID(RequirementID,CreatedDate
			,SubmissionStatus 
			,CandidateID 
			,PortalNameID 
			,IsShortlisted
			,IsInterview 
			,IsOfferAccepted 
			,ActionTaken 
			,ActionID 
			,HiringStatusID 
			,ClientID 
			,IsHired 
			,IsFreshCount)
		SELECT   
				rm.RequirementID
			    ,ActionTakenDate as CreatedDate
				,0
				,S.CandidateID
				,PortalNameID
				,IsShortlisted= 0
				,IsInterview=0 				
				,IsOfferAccepted=0
				,Ms.ActionTaken
				,Ss.ActionID
				,OAM.HiringStatusID
				,RM.ClientID 
				,IsHired=CASE WHEN SS.ActionID = 7
					AND Ms.actionTaken = 7
					AND OAM.HiringStatusID = 2
					AND isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) BETWEEN  @StartDate AND @EndDate
					AND RM.ClientID <> 110 THEN 1 ELSE 0 END
				
				,IsFreshCount = CASE WHEN @IsFreshCount=1 AND cp.CreatedDate>rm.CreatedDate THEN 
					1
				WHEN EXISTS (SELECT 1 FROM CandidateFlag Where FlagID = 12 and CandidateID = s.CandidateID) THEN 
					3
				ELSE 
					CASE WHEN cp.PortalID is not null AND cp.CreatedDate>rm.CreatedDate  THEN 
						2						 
					ELSE	 
						0
					END
				 END	
			FROM dbo.Selection AS S WITH (NOLOCK)
				INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
				INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
				INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
 				INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
				inner join UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID
				INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
				LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				LEFT JOIN Employment E  WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID				
				INNER JOIN CandidateMaster CM WITH(NOLOCK) ON cm.CandidateID=s.CandidateID
				LEFT OUTER  JOIN CandidatePortal CP WITH(NOLOCK)ON CP.CandidateID=CM.CandidateID	
				WHERE SS.CompanyID=@CompanyID
					AND SS.ActionID = 7
					AND Ms.actionTaken = 7
					AND OAM.HiringStatusID = 2
					AND isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) BETWEEN  @StartDate AND @EndDate
					AND RM.ClientID <> 110
					AND ((@PortalNameIDs IS NULL AND 1=1) OR (@PortalNameIDs IS NOT NULL AND CP.PortalNameID IN (SELECT data FROM DBO.Split(@PortalNameIDs, ','))))
			


		;with portaltotal as (
				SELECT
			    RequirementID
				,'Assessment' as [Status]
				,1 as SortOrder
				,SUM(CASE when ActionTaken=1
						THEN 1 else 0
                      END)  AS 'Total'
				,isnull(SUM(CASE when ActionTaken=1  AND IsFreshCount=0
						THEN 1 ELSE 0 
                      END),0) AS 'SourceProsTotal'

				,SUM(CASE when ActionTaken=1 AND ((@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2,3))) 
						THEN 1
                      END) AS 'PortalTotal'

				,SUM(CASE WHEN PortalNameID=1 and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						 
                      END) AS 'Monster'
				,SUM(CASE WHEN PortalNameID=2  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN
							1
                      END) AS 'CareerBuilder'
				,SUM(CASE WHEN PortalNameID=3  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1
                      END) AS 'Dice'
				,SUM(CASE WHEN PortalNameID=4  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'JobCircle'
				,SUM(CASE WHEN PortalNameID=5  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
											
                      END) AS 'SmartRecruiters'
				,SUM(CASE WHEN PortalNameID=6  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'TheLadders'
				,SUM(CASE WHEN PortalNameID=7  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'ZipRecruiters'
				,SUM(CASE WHEN PortalNameID=8  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'HotJobs'
				,SUM(CASE WHEN PortalNameID=9  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Google'
				,SUM(CASE WHEN PortalNameID=10  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Others'

				,SUM(CASE WHEN PortalNameID=11  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'RCIVeteran'
				,SUM(CASE WHEN PortalNameID=12  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'SourceVets'
				,SUM(CASE WHEN PortalNameID=13  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'LinkedIn'

				,SUM(CASE WHEN PortalNameID=14  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Craigslist'
				,SUM(CASE WHEN PortalNameID=15  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'UnemploymentSite'
				,SUM(CASE WHEN PortalNameID=16  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Indeed'
				,SUM(CASE WHEN PortalNameID=18  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'PSI'
				---========================================				
				,SUM(CASE WHEN PortalNameID=20  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'GlassDoor'
				,SUM(CASE WHEN PortalNameID=21  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'RangamTalentNetwork'
				,SUM(CASE WHEN PortalNameID=22  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'SourceAbledATS'
				,SUM(CASE WHEN PortalNameID=23  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Jooble'
				,SUM(CASE WHEN PortalNameID=24  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'IndeedFeed'
				,SUM(CASE WHEN PortalNameID=25  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'PostJobFree'
				,SUM(CASE WHEN PortalNameID=26  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'ProfessionalDiversityNetwork'
				,SUM(CASE WHEN PortalNameID=27  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'RangamChatbot'				
				---========================================

				,SUM(CASE WHEN ActionTaken=1 AND IsFreshCount=3
                      THEN 1                                         
                      END) AS 'CareerTotal'
				FROM #tmpReqID 
					   				
				GROUP BY RequirementID
				UNION ALL
			SELECT
			    RequirementID
				,'Submission' as [Status]
				,2 as SortOrder
				,SUM(CASE when SubmissionStatus=2 THEN 1 ELSE 0 END)   AS 'Total'
				,SUM(CASE when SubmissionStatus=2  AND IsFreshCount=0
						THEN 1
                      END) AS 'SourceProsTotal'

				,SUM(CASE when SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2,3))) 
						THEN 1
                      END) AS 'PortalTotal'

				,SUM(CASE WHEN PortalNameID=1 and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						 
                      END) AS 'Monster'
				,SUM(CASE WHEN PortalNameID=2  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN
							1
                      END) AS 'CareerBuilder'
				,SUM(CASE WHEN PortalNameID=3  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1
                      END) AS 'Dice'
				,SUM(CASE WHEN PortalNameID=4  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'JobCircle'
				,SUM(CASE WHEN PortalNameID=5  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
											
                      END) AS 'SmartRecruiters'
				,SUM(CASE WHEN PortalNameID=6  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'TheLadders'
				,SUM(CASE WHEN PortalNameID=7  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'ZipRecruiters'
				,SUM(CASE WHEN PortalNameID=8  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'HotJobs'
				,SUM(CASE WHEN PortalNameID=9  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Google'
				,SUM(CASE WHEN PortalNameID=10  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Others'
				,SUM(CASE WHEN PortalNameID=11  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'RCIVeteran'
				,SUM(CASE WHEN PortalNameID=12  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'SourceVets'
				,SUM(CASE WHEN PortalNameID=13  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'LinkedIn'

				,SUM(CASE WHEN PortalNameID=14  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Craigslist'
				,SUM(CASE WHEN PortalNameID=15  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'UnemploymentSite'
				,SUM(CASE WHEN PortalNameID=16  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Indeed'
				,SUM(CASE WHEN PortalNameID=18  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'PSI'
				---========================================				
				,SUM(CASE WHEN PortalNameID=20  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'GlassDoor'
				,SUM(CASE WHEN PortalNameID=21  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'RangamTalentNetwork'
				,SUM(CASE WHEN PortalNameID=22  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'SourceAbledATS'
				,SUM(CASE WHEN PortalNameID=23  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Jooble'
				,SUM(CASE WHEN PortalNameID=24  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'IndeedFeed'
				,SUM(CASE WHEN PortalNameID=25  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'PostJobFree'
				,SUM(CASE WHEN PortalNameID=26  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'ProfessionalDiversityNetwork'
				,SUM(CASE WHEN PortalNameID=27  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'RangamChatbot'				
				---========================================
				,SUM(CASE WHEN  SubmissionStatus=2 AND IsFreshCount=3
                      THEN 1                                         
                      END) AS 'CareerTotal'
				FROM #tmpReqID 					
				GROUP BY RequirementID
		UNION ALL			
			SELECT
			    RequirementID
				,'Shortlisted' as [Status]
				,3 as SortOrder
				,SUM(CASE when IsShortlisted=1
					THEN 1 else 0
                      END)  AS 'Total'
				,SUM(CASE when  IsShortlisted=1  AND IsFreshCount=0
						THEN 1
                      END) AS 'SourceProsTotal'

				,SUM(CASE when IsShortlisted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2,3))) 
						THEN 1
                      END) AS 'PortalTotal'

				,SUM(CASE WHEN PortalNameID=1 and IsShortlisted=1AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						 
                      END) AS 'Monster'
				,SUM(CASE WHEN PortalNameID=2  and IsShortlisted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN
							1
                      END) AS 'CareerBuilder'
				,SUM(CASE WHEN PortalNameID=3  and IsShortlisted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1
                      END) AS 'Dice'
				,SUM(CASE WHEN PortalNameID=4  and IsShortlisted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'JobCircle'
				,SUM(CASE WHEN PortalNameID=5  and IsShortlisted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
											
                      END) AS 'SmartRecruiters'
				,SUM(CASE WHEN PortalNameID=6  and IsShortlisted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'TheLadders'
				,SUM(CASE WHEN PortalNameID=7  and IsShortlisted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'ZipRecruiters'
				,SUM(CASE WHEN PortalNameID=8  and IsShortlisted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'HotJobs'
				,SUM(CASE WHEN PortalNameID=9  and IsShortlisted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Google'
				,SUM(CASE WHEN PortalNameID=10  and IsShortlisted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Others'

				,SUM(CASE WHEN PortalNameID=11  and IsShortlisted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'RCIVeteran'
				,SUM(CASE WHEN PortalNameID=12  and IsShortlisted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'SourceVets'
				,SUM(CASE WHEN PortalNameID=13  and IsShortlisted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'LinkedIn'

				,SUM(CASE WHEN PortalNameID=14  and IsShortlisted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Craigslist'
				,SUM(CASE WHEN PortalNameID=15  and IsShortlisted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'UnemploymentSite'
				,SUM(CASE WHEN PortalNameID=16  and IsShortlisted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Indeed'
				,SUM(CASE WHEN PortalNameID=18  and IsShortlisted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'PSI'
				---========================================				
				,SUM(CASE WHEN PortalNameID=20  and IsShortlisted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'GlassDoor'
				,SUM(CASE WHEN PortalNameID=21  and IsShortlisted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'RangamTalentNetwork'
				,SUM(CASE WHEN PortalNameID=22  and IsShortlisted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'SourceAbledATS'
				,SUM(CASE WHEN PortalNameID=23  and IsShortlisted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Jooble'
				,SUM(CASE WHEN PortalNameID=24  and IsShortlisted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'IndeedFeed'
				,SUM(CASE WHEN PortalNameID=25  and IsShortlisted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'PostJobFree'
				,SUM(CASE WHEN PortalNameID=26  and IsShortlisted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'ProfessionalDiversityNetwork'
				,SUM(CASE WHEN PortalNameID=27  and IsShortlisted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'RangamChatbot'				
				---========================================
				,SUM(CASE WHEN IsShortlisted=1 AND IsFreshCount=3
                      THEN 1                                         
                      END) AS 'CareerTotal'
				FROM #tmpReqID 
					   				
				GROUP BY RequirementID
			UNION ALL		
				SELECT
			    RequirementID
				,'Interview' as [Status]
				,4 as SortOrder
				,SUM(CASE when IsInterview=1 THEN 1 ELSE 0  END)  AS 'Total'
				,SUM(CASE when IsInterview=1 AND IsFreshCount=0
						THEN 1
                      END) AS 'SourceProsTotal'

				,SUM(CASE when IsInterview=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2,3))) 
						THEN 1 else 0
                      END) AS 'PortalTotal'

				,SUM(CASE WHEN PortalNameID=1 and IsInterview=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						 
                      END) AS 'Monster'
				,SUM(CASE WHEN PortalNameID=2  and  IsInterview=1  AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN
							1
                      END) AS 'CareerBuilder'
				,SUM(CASE WHEN PortalNameID=3  and  IsInterview=1  AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1
                      END) AS 'Dice'
				,SUM(CASE WHEN PortalNameID=4  and  IsInterview=1  AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'JobCircle'
				,SUM(CASE WHEN PortalNameID=5  and  IsInterview=1  AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
											
                      END) AS 'SmartRecruiters'
				,SUM(CASE WHEN PortalNameID=6  and  IsInterview=1  AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'TheLadders'
				,SUM(CASE WHEN PortalNameID=7  and  IsInterview=1  AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'ZipRecruiters'
				,SUM(CASE WHEN PortalNameID=8  and  IsInterview=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'HotJobs'
				,SUM(CASE WHEN PortalNameID=9  and  IsInterview=1  AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Google'
				,SUM(CASE WHEN PortalNameID=10  and  IsInterview=1  AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Others'

				,SUM(CASE WHEN PortalNameID=11  and  IsInterview=1  AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'RCIVeteran'
				,SUM(CASE WHEN PortalNameID=12  and  IsInterview=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'SourceVets'
				,SUM(CASE WHEN PortalNameID=13  and  IsInterview=1  AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'LinkedIn'

				,SUM(CASE WHEN PortalNameID=14  and  IsInterview=1  AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Craigslist'
				,SUM(CASE WHEN PortalNameID=15  and  IsInterview=1  AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'UnemploymentSite'
				,SUM(CASE WHEN PortalNameID=16  and  IsInterview=1  AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Indeed'
				,SUM(CASE WHEN PortalNameID=18  and  IsInterview=1  AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'PSI'
				---========================================				
				,SUM(CASE WHEN PortalNameID=20  and  IsInterview=1  AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'GlassDoor'
				,SUM(CASE WHEN PortalNameID=21  and  IsInterview=1  AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'RangamTalentNetwork'
				,SUM(CASE WHEN PortalNameID=22  and  IsInterview=1  AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'SourceAbledATS'
				,SUM(CASE WHEN PortalNameID=23  and  IsInterview=1  AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Jooble'
				,SUM(CASE WHEN PortalNameID=24  and  IsInterview=1  AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'IndeedFeed'
				,SUM(CASE WHEN PortalNameID=25  and  IsInterview=1  AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'PostJobFree'
				,SUM(CASE WHEN PortalNameID=26  and  IsInterview=1  AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'ProfessionalDiversityNetwork'
				,SUM(CASE WHEN PortalNameID=27  and  IsInterview=1  AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'RangamChatbot'				
				---========================================
				,SUM(CASE WHEN  IsInterview=1  AND IsFreshCount=3
                      THEN 1                                         
                      END) AS 'CareerTotal'
				FROM #tmpReqID 				   				
				GROUP BY RequirementID
			UNION ALL
		
		SELECT
			    RequirementID
				,'Offer Accepted' as [Status]
				,5 as SortOrder
				,SUM(CASE when IsOfferAccepted=1
						THEN 1 ELSE 0 END)  AS 'Total'
				,SUM(CASE when IsOfferAccepted=1  AND IsFreshCount=0
						THEN 1
                      END) AS 'SourceProsTotal'

				,SUM(CASE when IsOfferAccepted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2,3))) 
						THEN 1
                      END) AS 'PortalTotal'

				,SUM(CASE WHEN PortalNameID=1 and IsOfferAccepted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						 
                      END) AS 'Monster'
				,SUM(CASE WHEN PortalNameID=2  and IsOfferAccepted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN
							1
                      END) AS 'CareerBuilder'
				,SUM(CASE WHEN PortalNameID=3  and IsOfferAccepted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1
                      END) AS 'Dice'
				,SUM(CASE WHEN PortalNameID=4  and IsOfferAccepted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'JobCircle'
				,SUM(CASE WHEN PortalNameID=5  and IsOfferAccepted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
											
                      END) AS 'SmartRecruiters'
				,SUM(CASE WHEN PortalNameID=6  and IsOfferAccepted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'TheLadders'
				,SUM(CASE WHEN PortalNameID=7  and IsOfferAccepted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'ZipRecruiters'
				,SUM(CASE WHEN PortalNameID=8  and IsOfferAccepted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'HotJobs'
				,SUM(CASE WHEN PortalNameID=9  and IsOfferAccepted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Google'
				,SUM(CASE WHEN PortalNameID=10  and IsOfferAccepted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Others'

				,SUM(CASE WHEN PortalNameID=11  and IsOfferAccepted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'RCIVeteran'
				,SUM(CASE WHEN PortalNameID=12  and IsOfferAccepted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'SourceVets'
				,SUM(CASE WHEN PortalNameID=13  and IsOfferAccepted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'LinkedIn'

				,SUM(CASE WHEN PortalNameID=14  and IsOfferAccepted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Craigslist'
				,SUM(CASE WHEN PortalNameID=15  and IsOfferAccepted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'UnemploymentSite'
				,SUM(CASE WHEN PortalNameID=16  and IsOfferAccepted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Indeed'
				,SUM(CASE WHEN PortalNameID=18  and IsOfferAccepted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'PSI'

				---========================================				
				,SUM(CASE WHEN PortalNameID=20   and IsOfferAccepted=1AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'GlassDoor'
				,SUM(CASE WHEN PortalNameID=21   and IsOfferAccepted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'RangamTalentNetwork'
				,SUM(CASE WHEN PortalNameID=22   and IsOfferAccepted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'SourceAbledATS'
				,SUM(CASE WHEN PortalNameID=23   and IsOfferAccepted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Jooble'
				,SUM(CASE WHEN PortalNameID=24   and IsOfferAccepted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'IndeedFeed'
				,SUM(CASE WHEN PortalNameID=25   and IsOfferAccepted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'PostJobFree'
				,SUM(CASE WHEN PortalNameID=26   and IsOfferAccepted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'ProfessionalDiversityNetwork'
				,SUM(CASE WHEN PortalNameID=27   and IsOfferAccepted=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'RangamChatbot'				
				---========================================
				,SUM(CASE WHEN IsOfferAccepted=1 AND IsFreshCount=3
                      THEN 1                                         
                      END) AS 'CareerTotal'
				FROM #tmpReqID 					   				
				GROUP BY RequirementID
		UNION ALL		
			SELECT
			    RequirementID
				,'Hired' as [Status]
				,6 as SortOrder
				,SUM(CASE when IsHired=1 
						THEN 1
                      END)  AS 'Total'
				,SUM(CASE when IsHired=1 AND IsFreshCount=0 
						THEN 1
                      END) AS 'SourceProsTotal'

				,SUM(CASE when IsHired=1 AND ((@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2,3))) 
						THEN 1
                      END) AS 'PortalTotal'

				,SUM(CASE WHEN PortalNameID=1  and IsHired=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						 
                      END) AS 'Monster'
				,SUM(CASE WHEN PortalNameID=2 and IsHired=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN
							1
                      END) AS 'CareerBuilder'
				,SUM(CASE WHEN PortalNameID=3 and IsHired=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1
                      END) AS 'Dice'
				,SUM(CASE WHEN PortalNameID=4 and IsHired=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'JobCircle'
				,SUM(CASE WHEN PortalNameID=5 and IsHired=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
											
                      END) AS 'SmartRecruiters'
				,SUM(CASE WHEN PortalNameID=6  and IsHired=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'TheLadders'
				,SUM(CASE WHEN PortalNameID=7  and IsHired=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'ZipRecruiters'
				,SUM(CASE WHEN PortalNameID=8 and IsHired=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'HotJobs'
				,SUM(CASE WHEN PortalNameID=9 and IsHired=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Google'
				,SUM(CASE WHEN PortalNameID=10  and IsHired=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Others'

				,SUM(CASE WHEN PortalNameID=11  and IsHired=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'RCIVeteran'
				,SUM(CASE WHEN PortalNameID=12 and IsHired=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'SourceVets'
				,SUM(CASE WHEN PortalNameID=13 and IsHired=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'LinkedIn'

				,SUM(CASE WHEN PortalNameID=14  and IsHired=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Craigslist'
				,SUM(CASE WHEN PortalNameID=15  and IsHired=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'UnemploymentSite'
				,SUM(CASE WHEN PortalNameID=16 and IsHired=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Indeed'
				,SUM(CASE WHEN PortalNameID=18  and IsHired=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'PSI'
				---========================================				
				,SUM(CASE WHEN PortalNameID=20    and IsHired=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'GlassDoor'
				,SUM(CASE WHEN PortalNameID=21    and IsHired=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'RangamTalentNetwork'
				,SUM(CASE WHEN PortalNameID=22    and IsHired=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'SourceAbledATS'
				,SUM(CASE WHEN PortalNameID=23    and IsHired=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Jooble'
				,SUM(CASE WHEN PortalNameID=24    and IsHired=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'IndeedFeed'
				,SUM(CASE WHEN PortalNameID=25    and IsHired=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'PostJobFree'
				,SUM(CASE WHEN PortalNameID=26    and IsHired=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'ProfessionalDiversityNetwork'
				,SUM(CASE WHEN PortalNameID=27    and HiringStatusID = 2 and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'RangamChatbot'				
				---========================================
				,COUNT(CASE WHEN IsHired=1 AND IsFreshCount=3
                      THEN 1                                         
                      END) AS 'CareerTotal'
				FROM #tmpReqID 
					   				
				GROUP BY RequirementID

		)
		SELECT	pt.RequirementID
				,cm.ClientName
				,rm.RequirementCode
				,cat.CategoryName
				,pt.[Status]
				,pt.Total
				,pt.SourceProsTotal
				,pt.PortalTotal
				,PT.CareerTotal
				,pt.Monster
				,pt.CareerBuilder
				,pt.Dice
				,pt.JobCircle
				,pt.SmartRecruiters
				,pt.TheLadders
				,pt.ZipRecruiters
				,pt.HotJobs
				,pt.Google
				,pt.Others				
				,pt.LinkedIn
				,pt.SourceVets
				,pt.PSI
				,pt.GlassDoor
				,pt.RangamTalentNetwork
				,pt.SourceAbledATS
				,pt.Jooble
				,pt.IndeedFeed
				,pt.indeed
				,pt.PostJobFree
				,pt.ProfessionalDiversityNetwork
				,pt.RangamChatbot
				,PT.RCIVeteran
				,PT.Craigslist 
				,PT.UnemploymentSite			
				,Count(1) Over() TotalCount
		FROM portaltotal pt
				INNER JOIN RequirementMaster RM with(nolock)
					ON RM.RequirementID=pt.RequirementID
				INNER JOIN ClientMaster CM WITH(NOLOCK)
					ON CM.ClientID=RM.ClientID
				INNER JOIN CategoryMaster cat WITH(NOLOCK)
					ON cat.CategoryID=rm.CategoryID					
				--WHERE ((@Inhouse>0 AND 1=1)
				--					OR( @Inhouse=0 AND 
				--				(RM.ClientID<>@InHouseClientID
				--				OR (RM.RequirementID IN (
				--				(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)
				--						union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
				--						union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)
				--				))))
			ORDER BY RM.ClientID, pt.RequirementID,SortOrder

			OFFSET @firstRecord  Rows 
				Fetch Next @pageSize ROws Only OPTION (RECOMPILE);

		drop table #tmpReqID

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

