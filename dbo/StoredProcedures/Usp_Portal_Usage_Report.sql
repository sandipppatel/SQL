
CREATE PROCEDURE [Usp_Portal_Usage_Report]
/*
Author		: Haresh Kyada
Created On	: 14/11/2015
Description	: Submission Level Portal usages report 
Update by-Haresh 
Date : 07-13-2017
DESC : Added 11 to 18 portalID count
*/
	@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@ClientID INT=NULL
	,@PageNo INT=1
	,@PageSize INT=10
	,@IsFreshCount Bit=0 --default true for count fresh resume 
AS
BEGIN
	BEGIN TRY
		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		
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

		---  COMMENTED BY SANDIP PATEL ON 22032017 DUE TO MATCH SUBMISSION COUNT WITH ADMIN HEADER SUBMISSION COUNT
		SELECT  RequirementID
			,ClientID
			,RM.CreatedDate
			--,count(0) over() TotalCount
			INTO #tmpReqID
		FROM RequirementMaster RM  WHERE
			RM.ClientID=isnull(@ClientID,RM.ClientID) AND 
			RM.CreatedDate BETWEEN @StartDate AND @EndDate
			--ORDER BY RM.ClientID,RequirementID
			--OFFSET @firstRecord  Rows 
			--		Fetch Next @pageSize ROws Only OPTION (RECOMPILE);

		  ------- ADD BELOW CONDITION BY SANDIP PATEL ON 22032017 DUE TO MATCH SUBMISSION COUNT WITH ADMIN HEADER SUBMISSION COUNT
		  -----  START -----------
			 --SELECT  DISTINCT  
				--rm.RequirementID
			 --   ,cm.ClientID
			 --   ,RM.CreatedDate
			 --   --,COUNT(1) OVER() TotalCount

			 --   INTO #tmpReqID
		  --FROM MultipleSelection MS WITH (NOLOCK) 
				--inner join SingleSelection SS WITH (NOLOCK) 			ON ss.SelectionID=MS.SelectionID
				--inner join Selection S WITH (NOLOCK) 				ON S.SelectionID=Ms.SelectionID
				--INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK)		ON ST.MultipleSelectionID = MS.MultipleSelectionID
				--INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) 	ON SM.SubmissionID = ST.SubmissionID
				--inner join RequirementMaster RM  WITH (NOLOCK) 		ON S.RequirementID=RM.RequirementID	
				--INNER JOIN ClientMaster CM WITH (NOLOCK)			ON CM.ClientID = RM.ClientID					
				--WHERE  CAST( MS.ActionTakenDate AS DATE) 
				--    BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATE)
				--		AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATE)	
				--    AND CM.ClientID = ISNULL(@ClientID,CM.ClientID)
		  -----  END -----------



		;with tmp AS (SELECT     
				RM.RequirementID
				,S.RequirementID as SelecReqID
				,RM.CreatedDate
				,S.CandidateID
				,cp.PortalNameID
				,Ms.ActionTaken
				,sm.SubmissionStatus
				,hsm.HiringStatusID
				,IsFreshCount = CASE WHEN @IsFreshCount=1 AND cp.CreatedDate>rm.CreatedDate 
				THEN 
					1
				WHEN EXISTS (SELECT 1 FROM CandidateFlag Where FlagID = 12 and CandidateID = s.CandidateID) 
							 THEN 
								3
					ELSE CASE WHEN cp.PortalID is not null 
						THEN 
							2
						 
						ELSE	 
							0
						END
				 END
				 --,CASE WHEN exists (Select 1 from CandidateFlag Where FlagID = 12 and CandidateID = s.CandidateID) then 1 else 0 end IsRCI			
			FROM #tmpReqID RM 
				LEFT OUTER JOIN Selection S  WITH(NOLOCK) 
					ON RM.RequirementID=S.RequirementID				
				LEFT OUTER  JOIN SingleSelection SS WITH(NOLOCK)
					ON SS.SelectionID=S.SelectionID
				LEFT OUTER JOIN MultipleSelection MS WITH(NOLOCK)
					 ON Ms.SelectionID=SS.SelectionID 
				LEFT OUTER JOIN CandidateMaster CM WITH(NOLOCK) 
					ON cm.CandidateID=s.CandidateID
				LEFT OUTER  JOIN CandidatePortal CP WITH(NOLOCK) 
					ON CP.CandidateID=CM.CandidateID					
				LEFT OUTER JOIN SubmissionTXN sTxn WITH(NOLOCK) 
					ON sTxn.MultipleSelectionID=MS.MultipleSelectionID
				LEFT OUTER JOIN SubmissionMaster SM WITH(NOLOCK) 
					ON SM.SubmissionID=sTxn.SubmissionID
				LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) 
				ON MS.MultipleSelectionID = OAT.MultipleSelectionID
				LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
				LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON OAM.HiringStatusID = HSM.HiringStatusID
				------- ADD BELOW CONDITION BY SANDIP PATEL ON 22032017 DUE TO MATCH SUBMISSION COUNT WITH ADMIN HEADER SUBMISSION COUNT
				--WHERE 
				--    (((MS.ActionTaken = 3) AND SM.SubmissionStatus = 2 AND SS.ActionID = 3 )
				--	   OR 
				--	   (MS.ActionTaken = 1) AND SS.ActionID = 1)
				--	  AND  CAST( MS.ActionTakenDate AS DATE) 
				--		  BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATE) 
				--		  AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATE) 
		),
		portaltotal as (
			SELECT
			    RequirementID
				,'Assessment' as [Status]
				,1 as SortOrder
				,COUNT(CASE when ActionTaken=1
						THEN ActionTaken
                      END)  AS 'Total'
				,isnull(COUNT(CASE when ActionTaken=1  AND IsFreshCount=0
						THEN 1
                      END),0) AS 'SourceProsTotal'

				,COUNT(CASE when ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
						THEN ActionTaken
                      END) AS 'PortalTotal'

				,COUNT(CASE WHEN PortalNameID=1 and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						 
                      END) AS 'Monster'
				,COUNT(CASE WHEN PortalNameID=2  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN
							1
                      END) AS 'CareerBuilder'
				,COUNT(CASE WHEN PortalNameID=3  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1
                      END) AS 'Dice'
				,COUNT(CASE WHEN PortalNameID=4  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'JobCircle'
				,COUNT(CASE WHEN PortalNameID=5  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
											
                      END) AS 'SmartRecruiters'
				,COUNT(CASE WHEN PortalNameID=6  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'TheLadders'
				,COUNT(CASE WHEN PortalNameID=7  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'ZipRecruiters'
				,COUNT(CASE WHEN PortalNameID=8  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'HotJobs'
				,COUNT(CASE WHEN PortalNameID=9  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Google'
				,COUNT(CASE WHEN PortalNameID=10  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Others'

				,COUNT(CASE WHEN PortalNameID=11  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'RCIVeteran'
				,COUNT(CASE WHEN PortalNameID=12  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'SourceVets'
				,COUNT(CASE WHEN PortalNameID=13  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'LinkedIn'

				,COUNT(CASE WHEN PortalNameID=14  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Craigslist'
				,COUNT(CASE WHEN PortalNameID=15  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'UnemploymentSite'
				,COUNT(CASE WHEN PortalNameID=16  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Indeed'
				,COUNT(CASE WHEN PortalNameID=18  and ActionTaken=1 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'PSI'

				,COUNT(CASE WHEN ActionTaken=1 AND IsFreshCount=3
                      THEN 1                                         
                      END) AS 'CareerTotal'
				FROM tmp 
					   				
				GROUP BY RequirementID
		UNION ALL
			SELECT
			    RequirementID
				,'Submission' as [Status]
				,2 as SortOrder
				,COUNT(CASE when SubmissionStatus=2
						THEN 1
                      END)   AS 'Total'
				,isnull(COUNT(CASE when SubmissionStatus=2  AND IsFreshCount=0
						THEN 1
                      END),0) AS 'SourceProsTotal'

				,COUNT(CASE when SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
						THEN ActionTaken
                      END) AS 'PortalTotal'

				,COUNT(CASE WHEN PortalNameID=1 and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						 
                      END) AS 'Monster'
				,COUNT(CASE WHEN PortalNameID=2  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN
							1
                      END) AS 'CareerBuilder'
				,COUNT(CASE WHEN PortalNameID=3  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1
                      END) AS 'Dice'
				,COUNT(CASE WHEN PortalNameID=4  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'JobCircle'
				,COUNT(CASE WHEN PortalNameID=5  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
											
                      END) AS 'SmartRecruiters'
				,COUNT(CASE WHEN PortalNameID=6  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'TheLadders'
				,COUNT(CASE WHEN PortalNameID=7  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'ZipRecruiters'
				,COUNT(CASE WHEN PortalNameID=8  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'HotJobs'
				,COUNT(CASE WHEN PortalNameID=9  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Google'
				,COUNT(CASE WHEN PortalNameID=10  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Others'
				,COUNT(CASE WHEN PortalNameID=11  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'RCIVeteran'
				,COUNT(CASE WHEN PortalNameID=12  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'SourceVets'
				,COUNT(CASE WHEN PortalNameID=13  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'LinkedIn'

				,COUNT(CASE WHEN PortalNameID=14  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Craigslist'
				,COUNT(CASE WHEN PortalNameID=15  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'UnemploymentSite'
				,COUNT(CASE WHEN PortalNameID=16  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Indeed'
				,COUNT(CASE WHEN PortalNameID=18  and SubmissionStatus=2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'PSI'
				,COUNT(CASE WHEN  SubmissionStatus=2 AND IsFreshCount=3
                      THEN 1                                         
                      END) AS 'CareerTotal'
				FROM tmp 	
					--LEFT JOIN CandidateMaster CM WITH(NOLOCK) 
					--	ON cm.CandidateID=tmp.CandidateID
					--LEFT JOIN CandidatePortal CP WITH(NOLOCK) 
					--	ON CP.CandidateID=CM.CandidateID	
					--		AND CP.CreatedDate>=Case when @IsFreshCount=1 THEN 
					--				tmp.CreatedDate
					--		ELSE CP.CreatedDate
					--	END 
				--WHERE tmp.ActionTaken=3 
				GROUP BY RequirementID

UNION ALL
		
		SELECT
			    RequirementID
				,'Shortlisted' as [Status]
				,3 as SortOrder
				,COUNT(CASE when ActionTaken=4
						THEN ActionTaken
                      END)  AS 'Total'
				,isnull(COUNT(CASE when ActionTaken=4  AND IsFreshCount=0
						THEN 1
                      END),0) AS 'SourceProsTotal'

				,COUNT(CASE when ActionTaken=4 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
						THEN ActionTaken
                      END) AS 'PortalTotal'

				,COUNT(CASE WHEN PortalNameID=1 and ActionTaken=4 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						 
                      END) AS 'Monster'
				,COUNT(CASE WHEN PortalNameID=2  and ActionTaken=4 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN
							1
                      END) AS 'CareerBuilder'
				,COUNT(CASE WHEN PortalNameID=3  and ActionTaken=4 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1
                      END) AS 'Dice'
				,COUNT(CASE WHEN PortalNameID=4  and ActionTaken=4 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'JobCircle'
				,COUNT(CASE WHEN PortalNameID=5  and ActionTaken=4 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
											
                      END) AS 'SmartRecruiters'
				,COUNT(CASE WHEN PortalNameID=6  and ActionTaken=4 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'TheLadders'
				,COUNT(CASE WHEN PortalNameID=7  and ActionTaken=4 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'ZipRecruiters'
				,COUNT(CASE WHEN PortalNameID=8  and ActionTaken=4 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'HotJobs'
				,COUNT(CASE WHEN PortalNameID=9  and ActionTaken=4 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Google'
				,COUNT(CASE WHEN PortalNameID=10  and ActionTaken=4 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Others'

				,COUNT(CASE WHEN PortalNameID=11  and ActionTaken=4 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'RCIVeteran'
				,COUNT(CASE WHEN PortalNameID=12  and ActionTaken=4 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'SourceVets'
				,COUNT(CASE WHEN PortalNameID=13  and ActionTaken=4 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'LinkedIn'

				,COUNT(CASE WHEN PortalNameID=14  and ActionTaken=4 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Craigslist'
				,COUNT(CASE WHEN PortalNameID=15  and ActionTaken=4 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'UnemploymentSite'
				,COUNT(CASE WHEN PortalNameID=16  and ActionTaken=4 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Indeed'
				,COUNT(CASE WHEN PortalNameID=18  and ActionTaken=4 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'PSI'

				,COUNT(CASE WHEN ActionTaken=4 AND IsFreshCount=3
                      THEN 1                                         
                      END) AS 'CareerTotal'
				FROM tmp 
					   				
				GROUP BY RequirementID

UNION ALL
		
		SELECT
			    RequirementID
				,'Interview' as [Status]
				,4 as SortOrder
				,COUNT(CASE when ActionTaken=5
						THEN ActionTaken
                      END)  AS 'Total'
				,isnull(COUNT(CASE when ActionTaken=5  AND IsFreshCount=0
						THEN 1
                      END),0) AS 'SourceProsTotal'

				,COUNT(CASE when ActionTaken=5 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
						THEN ActionTaken
                      END) AS 'PortalTotal'

				,COUNT(CASE WHEN PortalNameID=1 and ActionTaken=5 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						 
                      END) AS 'Monster'
				,COUNT(CASE WHEN PortalNameID=2  and ActionTaken=5 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN
							1
                      END) AS 'CareerBuilder'
				,COUNT(CASE WHEN PortalNameID=3  and ActionTaken=5 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1
                      END) AS 'Dice'
				,COUNT(CASE WHEN PortalNameID=4  and ActionTaken=5 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'JobCircle'
				,COUNT(CASE WHEN PortalNameID=5  and ActionTaken=5 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
											
                      END) AS 'SmartRecruiters'
				,COUNT(CASE WHEN PortalNameID=6  and ActionTaken=5 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'TheLadders'
				,COUNT(CASE WHEN PortalNameID=7  and ActionTaken=5 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'ZipRecruiters'
				,COUNT(CASE WHEN PortalNameID=8  and ActionTaken=5 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'HotJobs'
				,COUNT(CASE WHEN PortalNameID=9  and ActionTaken=5 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Google'
				,COUNT(CASE WHEN PortalNameID=10  and ActionTaken=5 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Others'

				,COUNT(CASE WHEN PortalNameID=11  and ActionTaken=5 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'RCIVeteran'
				,COUNT(CASE WHEN PortalNameID=12  and ActionTaken=5 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'SourceVets'
				,COUNT(CASE WHEN PortalNameID=13  and ActionTaken=5 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'LinkedIn'

				,COUNT(CASE WHEN PortalNameID=14  and ActionTaken=5 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Craigslist'
				,COUNT(CASE WHEN PortalNameID=15  and ActionTaken=5 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'UnemploymentSite'
				,COUNT(CASE WHEN PortalNameID=16  and ActionTaken=5 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Indeed'
				,COUNT(CASE WHEN PortalNameID=18  and ActionTaken=5 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'PSI'

				,COUNT(CASE WHEN ActionTaken=5 AND IsFreshCount=3
                      THEN 1                                         
                      END) AS 'CareerTotal'
				FROM tmp 
					   				
				GROUP BY RequirementID

UNION ALL
		
		SELECT
			    RequirementID
				,'Offer Accepted' as [Status]
				,5 as SortOrder
				,COUNT(CASE when ActionTaken=7
						THEN ActionTaken
                      END)  AS 'Total'
				,isnull(COUNT(CASE when ActionTaken=7  AND IsFreshCount=0
						THEN 1
                      END),0) AS 'SourceProsTotal'

				,COUNT(CASE when ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
						THEN ActionTaken
                      END) AS 'PortalTotal'

				,COUNT(CASE WHEN PortalNameID=1 and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						 
                      END) AS 'Monster'
				,COUNT(CASE WHEN PortalNameID=2  and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN
							1
                      END) AS 'CareerBuilder'
				,COUNT(CASE WHEN PortalNameID=3  and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1
                      END) AS 'Dice'
				,COUNT(CASE WHEN PortalNameID=4  and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'JobCircle'
				,COUNT(CASE WHEN PortalNameID=5  and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
											
                      END) AS 'SmartRecruiters'
				,COUNT(CASE WHEN PortalNameID=6  and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'TheLadders'
				,COUNT(CASE WHEN PortalNameID=7  and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'ZipRecruiters'
				,COUNT(CASE WHEN PortalNameID=8  and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'HotJobs'
				,COUNT(CASE WHEN PortalNameID=9  and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Google'
				,COUNT(CASE WHEN PortalNameID=10  and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Others'

				,COUNT(CASE WHEN PortalNameID=11  and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'RCIVeteran'
				,COUNT(CASE WHEN PortalNameID=12  and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'SourceVets'
				,COUNT(CASE WHEN PortalNameID=13  and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'LinkedIn'

				,COUNT(CASE WHEN PortalNameID=14  and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Craigslist'
				,COUNT(CASE WHEN PortalNameID=15  and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'UnemploymentSite'
				,COUNT(CASE WHEN PortalNameID=16  and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Indeed'
				,COUNT(CASE WHEN PortalNameID=18  and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'PSI'

				,COUNT(CASE WHEN ActionTaken=7 AND IsFreshCount=3
                      THEN 1                                         
                      END) AS 'CareerTotal'
				FROM tmp 
					   				
				GROUP BY RequirementID
UNION ALL
		
		SELECT
			    RequirementID
				,'Hired' as [Status]
				,6 as SortOrder
				,COUNT(CASE when ActionTaken=7 and HiringStatusID = 2
						THEN ActionTaken
                      END)  AS 'Total'
				,isnull(COUNT(CASE when ActionTaken=7  AND IsFreshCount=0 and HiringStatusID = 2
						THEN 1
                      END),0) AS 'SourceProsTotal'

				,COUNT(CASE when ActionTaken=7  and HiringStatusID = 2 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
						THEN ActionTaken
                      END) AS 'PortalTotal'

				,COUNT(CASE WHEN PortalNameID=1  and HiringStatusID = 2 and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						 
                      END) AS 'Monster'
				,COUNT(CASE WHEN PortalNameID=2 and HiringStatusID = 2  and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN
							1
                      END) AS 'CareerBuilder'
				,COUNT(CASE WHEN PortalNameID=3 and HiringStatusID = 2  and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1
                      END) AS 'Dice'
				,COUNT(CASE WHEN PortalNameID=4 and HiringStatusID = 2  and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'JobCircle'
				,COUNT(CASE WHEN PortalNameID=5 and HiringStatusID = 2  and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
											
                      END) AS 'SmartRecruiters'
				,COUNT(CASE WHEN PortalNameID=6  and HiringStatusID = 2 and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'TheLadders'
				,COUNT(CASE WHEN PortalNameID=7  and HiringStatusID = 2 and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'ZipRecruiters'
				,COUNT(CASE WHEN PortalNameID=8 and HiringStatusID = 2  and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'HotJobs'
				,COUNT(CASE WHEN PortalNameID=9 and HiringStatusID = 2  and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Google'
				,COUNT(CASE WHEN PortalNameID=10  and HiringStatusID = 2 and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Others'

				,COUNT(CASE WHEN PortalNameID=11  and HiringStatusID = 2 and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'RCIVeteran'
				,COUNT(CASE WHEN PortalNameID=12 and HiringStatusID = 2  and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'SourceVets'
				,COUNT(CASE WHEN PortalNameID=13 and HiringStatusID = 2  and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'LinkedIn'

				,COUNT(CASE WHEN PortalNameID=14  and HiringStatusID = 2 and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Craigslist'
				,COUNT(CASE WHEN PortalNameID=15  and HiringStatusID = 2 and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'UnemploymentSite'
				,COUNT(CASE WHEN PortalNameID=16 and HiringStatusID = 2  and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'Indeed'
				,COUNT(CASE WHEN PortalNameID=18  and HiringStatusID = 2 and ActionTaken=7 AND( (@IsFreshCount=1 and IsFreshCount=1) OR (@IsFreshCount=0 and IsFreshCount in(1,2))) 
                      THEN 1						
                      END) AS 'PSI'

				,COUNT(CASE WHEN ActionTaken=7  and HiringStatusID = 2 AND IsFreshCount=3
                      THEN 1                                         
                      END) AS 'CareerTotal'
				FROM tmp 
					   				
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
				,pt.CareerTotal
				,pt.LinkedIn
				,pt.SourceVets
				,pt.PSI
				,Count(1) Over() TotalCount -- =(select top 1 TotalCount from #tmpReqID)
		FROM portaltotal pt
				INNER JOIN RequirementMaster RM with(nolock)
					ON RM.RequirementID=pt.RequirementID
				INNER JOIN ClientMaster CM WITH(NOLOCK)
					ON CM.ClientID=RM.ClientID
				INNER JOIN CategoryMaster cat WITH(NOLOCK)
					ON cat.CategoryID=rm.CategoryID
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

