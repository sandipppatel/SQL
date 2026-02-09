CREATE PROCEDURE [Beta_usp_Candidate_BasicDetails_Sandip]
--==========================================
-- Author		: Sandip PAtel
-- Updated On	: 26/11/2015
-- Description	: Fetch Basic Details for Candidate...
-- Parameters	: Exec [Beta_usp_Candidate_BasicDetails] 1,50, 'dotnet'
-- Exec Beta_usp_Candidate_BasicDetails  1,50,'""',NULL,NULL,NULL,NULL,27,NULL,NULL,NULL,NULL,NULL,0,0,0,1081,1,'ProfileUpdatedOn','DESC','0'
/*
		Exec [Beta_usp_Candidate_BasicDetails_Sandip]
			@ResumePostedStart  	 = '2022-01-01'
  			,@ResumePostedEnd 	 = '2022-03-30'
			,@SearchString  = '"Admin"'


*/
----------==================================================================
--DECLARE	
     @PageNo INT				 = 1
  	,@PageSize INT				 = 20 
  	,@SearchString VARCHAR(2000)	 = '""'---sherifshakir@live.com'
  	,@ZipCode VARCHAR(20)		 = NULL
  	,@Miles INT				 = 0
  	,@States VARCHAR(500)		 = NULL
  	,@PortalID INT				 = NULL
  	,@FlagID INT				 = NULL
  	,@ResumePostedStart DATETIME = '2020-01-01'
  	,@ResumePostedEnd DATETIME	 = '2022-04-30'
  	,@MinSalary DECIMAL(9,2)		 = NULL
  	,@MaxSalary DECIMAL(9,2)		 = NULL
  	,@Experiences VARCHAR(20)	 = NULL
  	,@IsRecentlySub BIT			 = 0
  	,@IsHired BIT				 = 0
  	,@IsTSC BIT				 = 0  -------IsRAR 
  	,@UserID INT				 = 0
  	,@CompanyID TINYINT			 = 1
  	,@OrderBy VARCHAR(50)		 = 'ProfileUpdatedOn'
  	,@SortBy VARCHAR(5)			 = 'DESC'
	,@ZIPCodeID INT=0
	--,@DateMinResumePosted INT=0
	--,@DateMaxResumePosted INT=0
  AS
  BEGIN
  	BEGIN TRY
  		BEGIN
  			SET NOCOUNT ON;
  			
  			DECLARE @cnt INT = 1, 
				@DayRange INT=1095,
				@TalenShowCaseFlag int=27, --as per production data
				@FirstRec INT
  			DECLARE @RoleID INT = (SELECT RoleID FROM UserMaster WITH(NOLOCK) WHERE UserID=@UserID)
  			
  			IF (@SearchString IS NULL OR @SearchString = '')
  			BEGIN
  				SET @SearchString = '""'
  			END
  
  			IF @FlagID IS NULL 
  				BEGIN
  					SET @FlagID=0
  				END
  		     IF @PortalID IS NULL 
  				BEGIN
  				    SET @PortalID = 0 
  				END 
  
  			IF @ZipCode = '' and @ZipCode = '0'
  				BEGIN
  					SET @ZipCode = NULL
  				END
  
			 
			
 			IF @ResumePostedStart ='' OR @ResumePostedStart IS NULL
  				BEGIN
  					SELECT @DayRange=Cast(KeyValue as int ) FROM AppConfig WITH(NOLOCK) WHERe CompanyID=@CompanyID AND KeyText='CandidateDetails.DateFilter.DateRange'
					SET @ResumePostedStart=DateAdd(day,-@DayRange,GETDATE())
					SET @ResumePostedEnd=GETDATE()
  				END
			
			SET @ResumePostedStart = @ResumePostedStart + '00:00:00.000'  			
			SET @ResumePostedEnd = @ResumePostedEnd + '23:59:59.999'  

  
  			SELECT @FirstRec = (@PageNo - 1) * @PageSize
  			IF (@OrderBy is null or @OrderBy='')
  				BEGIN
  					SET @OrderBy='ProfileUpdatedOn'
  				END
   
   

			DECLARE @Candidate TABLE (SNO INT, CandidateID INT, INDEX IX_CandicateVaribleTbl NONCLUSTERED(CandidateID DESC) )
			--DECLARE @CandidateS TABLE (SNO INT,  CandidateID INT,  INDEX IX_CandVaribleTbls NONCLUSTERED(CandidateID desc) )



  			--===first insert all candidate in temp===
  			IF @RoleID IN(19,20)
  				BEGIN
  					SET @PortalID=12 --(SOURCEVETS(VIA QUEST) PORTAL ID)
  				END 
  
  			
  
     				
  			--==============Insert into Temp Table.==================================================
  
  			IF @IsHired = 1 -- == Search In hired only CandidateMaster Table
  				BEGIN
  					INSERT INTO  @Candidate(SNO, CandidateID)
  					SELECT @cnt, hc.CandidateID
  					FROM Beta_vw_HiredCandidateList hc  WITH(NOLOCK) 
  					WHERE hc.CompanyID=@CompanyID
  				END
  			ELSE
  				BEGIN
					IF (@ResumePostedStart IS NOT NULL)
  						BEGIN	  			
						---Select 'IF (@ResumePostedStart IS NOT NULL)'
  						   INSERT INTO  @Candidate(SNO, CandidateID)
  						   SELECT @cnt , CM.CandidateID FROM CandidateMaster CM WITH(NOLOCK)
  							WHERE ProfileUpdatedOn  
							BETWEEN  @ResumePostedStart and @ResumePostedEnd  
  							AND CM.CompanyID  = @CompanyID 
							AND CM.IsRAR = @IsTSC 	
  							AND NOT EXISTS(SELECT 1 FROM Beta_vw_HiredCandidateList hc  WITH(NOLOCK) Where hc.CandidateID = CM.CandidateID)  						   					
							 AND ((@FlagID > 0 and 1=1)
  								  OR
  								  (@FlagID = 0 AND  NOT EXISTS
  								  (Select 1 from CandidateFlag CF WITH (NOLOCK)  
  								    WHERE CF.FlagID IN (8,11,14) AND CF.CandidateID=CM.CandidateID
  								  )))
					
						END
  				END

  			
  				    
  				
  			--====end of insert temp================
  		--SELECT top 10 * FROM @Candidate T --WHERE T.CandidateID     = 1071843
  		--SELECT Count(1) FROM @Candidate T --WHERE T.CandidateID     = 1071843
  			--INSERT INTO @CandidateS(SNO, CandidateID)
  			--SELECT @CNT AS SNO, CandidateID FROM @Candidate s  
			
			--IF(@FlagID=@TalenShowCaseFlag)
			--	BEGIN
			--		INSERT INTO  @Candidate
  	--				SELECT hc.CandidateID
  	--				FROM Beta_vw_HiredCandidateList hc  WITH(NOLOCK) 
  	--				WHERE hc.CompanyID=@CompanyID

			--		INSERT INTO  @CandidateS(SNO, CandidateID)
			--		SELECT DISTINCT @cnt, CF.CandidateID FROM Beta_vw_HiredCandidateList hc  WITH(NOLOCK) 
			--			INNER JOIN  CandidateFlag cf WITH (NOLOCK)  ON cf.CandidateID=hc.CandidateID
  	--				WHERE cf.FlagID =@TalenShowCaseFlag--talen show case flag
			--	END
			---=========Portal ID====================
			IF @PortalID > 0 
  				BEGIN
					SET @cnt=@cnt+1
  					INSERT INTO   @Candidate(SNO, CandidateID)
  					SELECT DISTINCT @cnt,CP.CandidateID
  					FROM CandidatePortal CP WITH (NOLOCK)
						INNER JOIN @Candidate T ON T.CandidateID = CP.CandidateID						
  					WHERE  CP.PortalNameID= @PortalID
  							AND CP.CompanyID = @CompanyID  	
					 				
  				END
			---=========Portal ID====================

  			-----===Search By Candidate Flag =====================================================================================
  			IF @FlagID>0
  				BEGIN
  					IF @FlagID=10 -- ALL FLAG Filter 
  						BEGIN
  						----FlagID	FlagName
  						----4	Archive	
  						----5	Hotlist	
  						----8	Not hireable	
  						----9	RangamH1	
  						----10	All	
  						----11	Unsubscribe	
  						----12	From RCI	
  						----17	Anniversary	
  						----18	Pipeline	
  						----19	Veteran/Milltary
  						IF @RoleID in(1, 2, 5, 6, 9, 14 )
  							BEGIN
  								SET @cnt=@cnt+1  							
  								INSERT INTO  @Candidate(SNO, CandidateID)
  								SELECT DISTINCT @cnt, cf.CandidateID
  								FROM CandidateFlag cf WITH (NOLOCK)  
									INNER JOIN @Candidate T ON T.CandidateID = cf.CandidateID
  									WHERE FlagID in(4,5,8,9,11,17,18,19)
  										AND CompanyID=@CompanyID
  										
  							END
  						ELSE
  							BEGIN
  								SET @cnt=@cnt+1  							
  								INSERT INTO  @Candidate(SNO, CandidateID)
  								SELECT DISTINCT @cnt, CF.CandidateID
  								FROM CandidateFlag cf WITH (NOLOCK)  
									INNER JOIN @Candidate T ON T.CandidateID = cf.CandidateID
  									WHERE FlagID in(4,5,9,17,18,19)
  										AND CompanyID=@CompanyID
  							END
  						END
  					ELSE
  						BEGIN
  							SET @cnt=@cnt+1
  						
  							INSERT INTO  @Candidate(SNO, CandidateID)
  							SELECT DISTINCT @cnt, CF.CandidateID
  							FROM CandidateFlag cf WITH (NOLOCK)  
									INNER JOIN @Candidate T ON T.CandidateID = cf.CandidateID
  								WHERE FlagID = @FlagID 
  									AND CompanyID=@CompanyID	
									AND (( @FlagID in (14,8,11,4)  AND 1=1)
											 OR (@FlagID not in (14,8,11,4)  
											 AND NOT EXISTS(Select 1 from CandidateFlag cf1 WITH (NOLOCK) where cf1.FlagID in (14,8,11,4)  
													   and  cf.CandidateID = cf1.CandidateID)))
							IF(@FlagID=@TalenShowCaseFlag)
								BEGIN
  									SET @cnt=@cnt+1
									INSERT INTO  @Candidate(SNO, CandidateID)
									SELECT DISTINCT @cnt, CF.CandidateID FROM Beta_vw_HiredCandidateList hc  WITH(NOLOCK) 
										INNER JOIN  CandidateFlag cf WITH (NOLOCK)  ON cf.CandidateID=hc.CandidateID
										INNER JOIN @Candidate T ON T.CandidateID = cf.CandidateID
  									WHERE cf.FlagID =@TalenShowCaseFlag--talen show case flag
								END							
  						END
  				END
				 
  			----======Search By Recently Submission ================================
  			IF @IsRecentlySub=1
  				BEGIN
  					SET @cnt=@cnt+1  					
  					INSERT INTO  @Candidate(SNO, CandidateID)					
  					SELECT DISTINCT @cnt, S.CandidateID	FROM Selection S WITH (NOLOCK)
  						INNER JOIN MultipleSelection MS WITH (NOLOCK) ON Ms.SelectionID = s.SelectionID
						INNER JOIN @Candidate T ON T.CandidateID = s.CandidateID
  						WHERE ms.ActionTaken = 3
  							AND ms.ActionTakenDate BETWEEN DATEADD(MONTH, - 1, GETDATE())
  							AND GETDATE()
  							AND s.CompanyID=@CompanyID		
  											
  				END
  
  			----======Search By Experience ================================
  
  		  --1, "Less than 1 Year"
              --2, "1+ to 2 Years" 
              --3, "2+ to 5 Years" 
              --4, "5+ to 7 Years" 
              --5, "7+ to 10 Years"
              --6, "more than 10 Years" 
  
  			 IF @Experiences IS NOT NULL AND @Experiences<>''
  				BEGIN
  					SET @cnt=@cnt+1
  
  					--IF OBJECT_ID('tempdb..#TmpExp') IS NOT NULL
  					--	  BEGIN
  					--		 DROP TABLE #TmpExp;
  					--	  END;
  					   --CREATE TABLE #TmpExp

  					   DECLARE @TmpExp TABLE 
  					   (ID    INT,
  					    DATA  INT,
  					    MinVl INT,
  					    MaxVl INT
  					   );
  					   INSERT INTO @TmpExp
  							SELECT *,
  								  CASE
  									 WHEN DATA = 1
  									 THEN 0
  									 WHEN DATA = 2
  									 THEN 1
  									 WHEN DATA = 3
  									 THEN 2
  									 WHEN DATA = 4
  									 THEN 5
  									 WHEN DATA = 5
  									 THEN 7
  									 WHEN DATA = 6
  									 THEN 10
  								  END MinVl,
  								  CASE
  									 WHEN DATA = 1
  									 THEN 1
  									 WHEN DATA = 2
  									 THEN 2
  									 WHEN DATA = 3
  									 THEN 5
  									 WHEN DATA = 4
  									 THEN 7
  									 WHEN DATA = 5
  									 THEN 10
  									 WHEN DATA = 6
  									 THEN 100
  								  END MaxVl
  							FROM DBO.Split(@Experiences, ',');
  					
  					  
  					 
  
  					INSERT INTO @Candidate(SNO, CandidateID)		
  					SELECT DISTINCT @cnt, CR.CandidateID
  					FROM ExperienceDetail ed WITH(NOLOCK)
  						INNER JOIN ResumeExperiences RS WITH(NOLOCK) 
  							ON rs.ExperiencesID=ed.ExperiencesID
  						INNER JOIN CandidateResume cr WITH(NOLOCK) 
  							ON cr.ResumeID=rs.ResumeID
						INNER JOIN  @Candidate T ON T.CandidateID = CR.CandidateID
  							WHERE  ed.CompanyID=@CompanyID
  							AND EXISTS
  								    (
  									   SELECT 1
  									   FROM @TmpExp
  									   WHERE ed.TotalYears >= MinVl
  										    AND ed.TotalYears <= MaxVl
  								    ) ;
  
  							 				
  				END
  			----===END OF EXPERIENCES
  
  			----====ZIPCODES AND MILES RADIUS======================
  			IF (@Zipcode IS NOT NULL)
  				BEGIN
					DECLARE @CountryID INT=0
					IF @ZIPCodeID>0 OR @ZIPCodeID IS NOT NULL
						BEGIN
							SELECT @CountryID=CountryID  
							FROM StateMaster SM WITH(NOLOCK)
								INNER JOIN CityMaster CM WITH(NOLOCK)
									ON CM.stateID=SM.StateID
								INNER JOIN ZIPCodeMaster ZM WITH(NOLOCK) 
  									ON  ZM.CityID=CM.CityID
  							WHERE CM.CompanyID=@CompanyID
								AND ZM.ZIPCodeID=@ZIPCodeID
						END
					ELSE 
						BEGIN
							SET @CountryID=1 --USA
						END
						 
  
  
  					DECLARE @GEO1 GEOGRAPHY
  					DECLARE @StartLatitude FLOAT
  					DECLARE @StartLongitude FLOAT
   
  					SET @cnt=@cnt+1
  
  					--==Add Condition for @Mile is Zero then handle minimum Miles = 5
  					IF (@Miles IS NULL OR @Miles = 0)
  						BEGIN
  							SET @Miles = 0
  						END
  					SELECT @StartLatitude = Latitude,@StartLongitude = Longitude
  						FROM Zipcodemaster ZM WITH (NOLOCK)
						INNER JOIN CityMaster CM WITH(NOLOCK)
							ON CM.CityID=ZM.CityID
						INNER JOIN StateMaster SM WITH(NOLOCK)
							ON SM.StateID=CM.StateID  							
  						WHERE ZipCode = @Zipcode
							AND SM.CountryID=@CountryID
				 
  					SET @geo1= CASE WHEN @StartLatitude IS NOT NULL THEN GEOGRAPHY::Point(@StartLatitude, @StartLongitude, 4326) ELSE NULL END
   
  					--==EXCLUDES CANDIDATE WHO IS NOT ON ZIPCODE AND MILES RANGE
					

  					INSERT INTO @Candidate(SNO, CandidateID)
  					SELECT @cnt, CM.CandidateID
  						FROM CandidateContactTxn CM WITH (NOLOCK)  
  							INNER JOIN AddressMaster AM WITH (NOLOCK) 
  								ON AM.AddressID=CM.AddressID
  							INNER JOIN ZIPCodeMaster ZM WITH(NOLOCK) 
  								ON  ZM.ZIPCodeID=AM.ZIPCodeID
							INNER JOIN  @Candidate T ON T.CandidateID = CM.CandidateID
  							WHERE CM.CompanyID=@CompanyID								
  								AND ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(Latitude,0),ISNULL(Longitude,0), 4326)))/ 1609.344, 2) <= @MILES
					
					-------- Relocation code Commented. 08/Jan/2021
					/*			
  				    UNION  
				    SELECT @cnt, CRLCM.CandidateID FROM CandidateRelocation CRLCM WITH(NOLOCK) 
							INNER JOIN StateMaster SMS WITH(NOLOCK)
								ON SMS.StateID = CRLCM.StateID
							WHERE SMS.StateID IN (Select StateID from vw_AddressDetail Where ZIPCode = @ZipCode)
								AND CRLCM.CompanyID=@CompanyID
								AND SMS.CountryID=@CountryID 
								AND EXISTS (SELECT 1 FROM @Candidate T WHERE T.CandidateID = CRLCM.CandidateID)
				    UNION  
				    SELECT @cnt, CRLCM.CandidateID FROM CandidateRelocation CRLCM WITH(NOLOCK) 
							INNER JOIN CityMaster city WITH(NOLOCK)
								ON city.CityID = CRLCM.CityID
							INNER JOIN StateMaster SMS WITH(NOLOCK)
								ON SMS.StateID = city.StateID
							WHERE city.CityID IN (Select CityID from vw_AddressDetail Where ZIPCode = @ZipCode )
								AND SMS.CountryID=@CountryID
								AND CRLCM.CompanyID=@CompanyID
								AND EXISTS (SELECT 1 FROM @Candidate T WHERE T.CandidateID = CRLCM.CandidateID)
					   */

  					 
  				END
  			----=-==END OF ZIPCODE AND MILES======================================
  
  			----===EXCLUDE CANDIDATE NOT IN THIS STATE
  			IF @States IS NOT NULL AND @States <> ''
  				BEGIN
  					SET @cnt=@cnt+1
  
  					INSERT INTO @Candidate(SNO, CandidateID)					
  						SELECT @cnt, CRLSM.CandidateID FROM CandidateRelocation CRLSM WITH(NOLOCK) 
  							INNER JOIN StateMaster SM WITH (NOLOCK) 
  								ON SM.StateID=CRLSM.StateID
							INNER JOIN @Candidate T 
								ON T.CandidateID = CRLSM.CandidateID
  							WHERE SM.StateName IN (Select Data from dbo.Split(@States,','))
  								AND CRLSM.CompanyID=@CompanyID
  
  						UNION ALL
  						SELECT @cnt, CRLCM.CandidateID FROM CandidateRelocation CRLCM WITH(NOLOCK) 
  							INNER JOIN CityMaster City WITH (NOLOCK) 
  								ON City.CityID=CRLCM.CityID
  							INNER JOIN StateMaster SMS WITH(NOLOCK)
  								ON SMS.StateID = City.StateID
							INNER JOIN @Candidate T 
								ON T.CandidateID = CRLCM.CandidateID
  							WHERE SMS.StateName IN (Select Data from dbo.Split(@States,','))
  								AND CRLCM.CompanyID=@CompanyID
  
  					
  				END
  			
  			----==END OF CANDIDATE FROM STATES
  			
  			----===EXCLUDE CANDIDATE NOT IN THIS SALARY RANGE
  			IF @MinSalary IS NOT NULL  AND @MinSalary<>0
  				BEGIN
  					SET @cnt=@cnt+1
  
  					IF @MaxSalary IS NULL OR @MaxSalary=0
  						BEGIN
  							SET @MaxSalary=999999
  						END
  
  					INSERT INTO  @Candidate(SNO, CandidateID)		
  					SELECT DISTINCT @cnt, CS.CandidateID FROM CandidateSalary CS WITH(NOLOCK)
							INNER JOIN @Candidate T ON T.CandidateID = CS.CandidateID
  						WHERE CS.MinSalary>=@MinSalary AND CS.MaxSalary<=@MaxSalary						
  							AND CS.CompanyID=@CompanyID
  
  				END
  			
  			----===SEARCH KEYWORDS STRING===========================================
  			IF @SearchString IS NOT NULL AND @SearchString <> '' AND @SearchString <> '""'
  				BEGIN
  					SET @cnt=@cnt+1
  					
  					INSERT INTO  @Candidate(SNO, CandidateID)		
  					Select CNT,CandidateID FROM (
					SELECT @cnt as CNT, CR.CandidateID FROM CandidateResume CR WITH (NOLOCK) 
							--INNER JOIN @Candidate T ON T.CandidateID = CR.CandidateID
					 WHERE CONTAINS(ResumeContent, @SearchString)
  								--AND EXISTS (SELECT 1 FROM @Candidate T WHERE T.CandidateID = CR.CandidateID)
  					   
  					--UNION ON --ON 29-03-2019 Not Search With ZipCode When Enter In Search String
  					--SELECT @cnt,  CCT.CandidateID
  					--	FROM CandidateContactTxn  CCT WITH (NOLOCK)
  					--		INNER JOIN AddressMaster AM With (NOLOCK) on AM.AddressID = CCT.AddressID
  					--		INNER JOIN ZIPCodeMASter With (NOLOCK)  ON ZIPCodeMASter.ZIPCodeID = Am.ZIPCodeID
  					--	WHERE  CONTAINS(ZIPCode, @SearchString)
  					--		AND CCT.CompanyID=@CompanyID
  					--		AND EXISTS (SELECT 1 FROM @Candidate T WHERE T.CandidateID = CCT.CandidateID)
  
  					--UNION
  					--SELECT @cnt,  CandidateID FROM CandidateMaster CAM WITH (NOLOCK) 
  					--	WHERE CONTAINS((Email,FirstName,LastName,Home,Fax,Mobile,Work,WorkExt), @SearchString)
  					--		AND CompanyID=@CompanyID
  					--		AND EXISTS (SELECT 1 FROM @Candidate T WHERE T.CandidateID = CAM.CandidateID)
  
  					
  					UNION all
  					SELECT @cnt  as CNT,  CandidateID FROM CandidateMaster CBS WITH (NOLOCK)  
  						  WHERE CONTAINS((Email,FirstName,LastName,Home,Fax,Mobile,Work,WorkExt), @SearchString)
  								--AND EXISTS (SELECT 1 FROM @Candidate T WHERE T.CandidateID = CBS.CandidateID)
  						  
  					
  					UNION all
  					SELECT @cnt  as CNT, CandidateID FROM CandidateAdditionalEmail CAE WITH (NOLOCK)  WHERE CONTAINS(AdditionalEmail, @SearchString)
  						AND CAST(CompanyID as INT ) = CAST(@CompanyID as INT)
  						--AND EXISTS (SELECT 1 FROM @Candidate T WHERE T.CandidateID = CAE.CandidateID)
				)x  Where EXISTS (SELECT 1 FROM @Candidate T WHERE T.CandidateID = x.CandidateID)
  
  				END
  
   

				DECLARE @FinalCandidateList TABLE (ID INT IDENTITY(1,1), CandidateID INT, TotalCNT INT , INDEX IX_CandicateVaribleTblfinallist NONCLUSTERED(CandidateID))
  			----==================================================================
  			--REMOVE Duplicate 	
			
			 
  			;WITH CandidateIDs  AS 
  			(
  				SELECT ROW_NUMBER() OVER(PARTITION BY tt.CandidateID ORDER BY tt.CandidateID) RN, 
  				tt.CandidateID,Sno 
  				FROM @Candidate tt 
  			)				
  			INSERT INTO @FinalCandidateList(CandidateID, TotalCNT)
  			SELECT ttt.CandidateID, 
  				    Count(ttt.CandidateID) OVER()
  			FROM CandidateIDs   ttt 
  				INNER JOIN CandidateMaster CM WITH (NOLOCK) on cm.CandidateID=ttt.CandidateID
  			WHERE RN = @cnt
				 
  				   
  			 ORDER BY 				
  						CASE WHEN @OrderBy = 'Email' and @SortBy='ASC' THEN CM.Email
  							END ASC,
  						CASE WHEN @OrderBy = 'Email' and @SortBy='DESC' THEN CM.Email
  							END DESC, 
  						CASE WHEN @OrderBy = 'FirstName' and @SortBy='ASC'  THEN CM.FirstName
  							END ASC,
  						CASE WHEN @OrderBy = 'FirstName' and @SortBy='DESC' THEN CM.FirstName
  							END DESC,
  					    CASE WHEN @OrderBy = 'CandidateID' and @SortBy='ASC'  THEN CM.CandidateID
  						     END DESC,
  					    CASE WHEN @OrderBy = 'CandidateID' and @SortBy='DESC' THEN CM.CandidateID
  						     END DESC,
  						CASE WHEN @OrderBy = 'ProfileUpdatedOn' and @SortBy='ASC'  THEN CM.ProfileUpdatedOn
  						     END ASC,
  						CASE WHEN @OrderBy = 'ProfileUpdatedOn' and @SortBy='DESC' THEN CM.ProfileUpdatedOn
  						     END DESC
  						OFFSET @FirstRec Rows
  						FETCH NEXT @PageSize Rows ONLY
  						--OPTION (RECOMPILE);
  				 


  				
  			 SELECT  CM.CandidateID
  				,ISNULL(NULLIF(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),ISNULL(Email,'cm'))AS CandidateName				
  				,ZM.ZIPCode
  				,CONCAT(CITYM.CityName , ',' , STM.StateShortName , ', ' , ContM.CountryShortName) AS MainAddress
  				,CM.Email
				
 				,Home=CASE WHEN CM.candidateID>0 THEN  'XXX-XXX-' + RIGHT(CM.Home,4) ELSE CM.Home END
 				,Mobile=CASE WHEN CM.candidateID>0 THEN 'XXX-XXX-' + RIGHT(CM.Mobile,4) ELSE CM.Mobile END
 				,Work=CASE WHEN CM.candidateID>0 THEN 'XXX-XXX-' + RIGHT(CM.Work,4) ELSE CM.Work END
 
  				,CM.CreatedDate
				,SubmissionHistory = (
				SELECT COUNT(1) AS SubmissionHistory
  						FROM Selection S WITH (NOLOCK)
  							INNER JOIN MultipleSelection MS WITH (NOLOCK) ON s.SelectionID = MS.SelectionID
  						WHERE ms.ActionTaken >= 3 and s.CandidateID = CM.CandidateID
				)
					
  				,IsHotListed = (Select Count(1) FROM CandidateFlag cfg WITH (NOLOCK) 
									WHERE  cfg.FlagID = 5 And cfg.CandidateID = CM.CandidateID )
  				,IsDNC = (Select Count(1) FROM CandidateFlag cfg WITH (NOLOCK) 
									WHERE  cfg.FlagID = 14 And cfg.CandidateID = CM.CandidateID )
  				,CM.VerifiedByEmail
  				,cm.ProfileUpdatedOn
  				,JobType = (SELECT top 1  LTRIM(RTRIM(Convert(varchar(500), jm.JobTypeText)))
					FROM CandidateJobtypeTxn JTM WITH (NOLOCK) 
					INNER JOIN JobTypeMaster jm WITH (NOLOCK) ON jm.JobTypeID= jtm.JobTypeID
					where jtm.CandidateID = cM.CandidateID)
  				,cm.Relocation
  				,vm.VisaName
  				,ed.TotalYears
  				,cs.MinSalary
  				,cs.MaxSalary
  				,CandidateSkills=STUFF((
  					SELECT ', ' + sm.SkillName
  					FROM SkillMaster SM WITH (NOLOCK)
  						INNER JOIN SkillDetail SD WITH (NOLOCK) ON SD.SkillID = SM.SkillID
  						INNER JOIN ResumeSkills RS WITH (NOLOCK) ON RS.SkillsID = SD.SkillsID
  						INNER JOIN CandidateResume CR WITH (NOLOCK) ON CR.ResumeID = RS.ResumeID
  					WHERE CR.CandidateID = Cm.CandidateID						
  					FOR XML Path('')
  					), 1, 1, '')
  				,PreferredCity = STUFF((SELECT ', ' + RCityM1.CityName FROM CandidateRelocation CRL1 WITH(NOLOCK) 
  					LEFT JOIN CityMaster RCityM1 WITH (NOLOCK) ON RCityM1.CityID = CRL1.CityID
  						WHERE CRL1.CandidateID = ttt.CandidateID
  						FOR XML PATH ('')),1,2,'')
  				,PreferredState = STUFF((SELECT ', ' + RSM.StateName FROM CandidateRelocation CRL WITH(NOLOCK)
  					LEFT JOIN StateMaster RSM WITH (NOLOCK) ON  RSM.StateID = CRL.StateID 
  						WHERE CRL.CandidateID = ttt.CandidateID
  						FOR XML PATH ('')),1,2,'')

  			 
  				,ttt.TotalCNT AS TotalCount 
				,IsTalentShowcase = (Select Count(1) FROM CandidateFlag cfg WITH (NOLOCK) 
									WHERE  cfg.FlagID = 14 And cfg.CandidateID = CM.CandidateID )
				, CandidateJobTitle = (Select top 1 CPE.JobTitle from 
  						 CandidatePastEmployment CPE WITH(NOLOCK) Where CPE.CandidateID =  CM.CandidateID and CPE.JobTitle IS NOT NULL ORDER BY EndDate DESC
				)
  				FROM @FinalCandidateList  ttt 
  				INNER JOIN CandidateMaster CM WITH (NOLOCK) on cm.CandidateID=ttt.CandidateID
  				LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
  				LEFT JOIN candidateCONtacttxn CCT WITH (NOLOCK) ON CM.CandidateID = CCT.candidateID				
  				LEFT JOIN AddressMaster AM WITH (NOLOCK) ON AM.addressID = CCT.addressID
  				LEFT JOIN dbo.ZIPCodeMaster AS ZM WITH (NOLOCK) ON AM.ZIPCodeID = ZM.ZIPCodeID 
                LEFT JOIN dbo.CityMaster AS CITYM WITH (NOLOCK) ON CITYM.CityID = ZM.CityID 
                LEFT JOIN dbo.StateMaster AS STM WITH (NOLOCK) ON STM.StateID = CITYM.StateID
				LEFT JOIN dbo.CountryMaster AS ContM WITH (NOLOCK) ON ContM.CountryID = STM.CountryID 

  				LEFT JOIN CandidateVisa cv WITH (NOLOCK) ON cv.CandidateID = CM.CandidateID
  				LEFT JOIN VisaMaster VM WITH (NOLOCK) ON vm.VisaID = cv.VisaID
  				LEFT JOIN ResumeExperiences RE WITH (NOLOCK) ON RE.ResumeID = CR.ResumeID
  				LEFT JOIN ExperienceDetail ED WITH (NOLOCK) ON ED.ExperiencesID = RE.ExperiencesID
  				LEFT JOIN ExperienceJobTitle EJT WITH (NOLOCK) ON EJT.ExperienceDetailID = ED.ExperienceDetailID
  				LEFT JOIN CandidateSalary CS WITH (NOLOCK) ON cs.CandidateID = cm.CandidateID 
  				 
				Order by ttt.ID
  				---OPTION (RECOMPILE);
  				 


			-----==============Insert into Search Query log Table.==================================================
  			--DECLARE  @SearchQueryLogIdVal TABLE (SearchQueryLogId INT)
  
  			--INSERT INTO @SearchQueryLogIdVal(SearchQueryLogId)	
  			EXEC [dbo].[usp_IU_SearchQueryLog] 
  				@SearchQueryLogId  = 0,
  				@StoredProcName  = 'Beta_usp_Candidate_BasicDetails',
  				@SearchString = @SearchString,
  				@UserID = @UserID
  
  			SET NOCOUNT OFF;
  
  		END
  	END TRY
  
  	BEGIN CATCH
  		EXEC uspErrorHandling
  	END CATCH;
  END

GO

