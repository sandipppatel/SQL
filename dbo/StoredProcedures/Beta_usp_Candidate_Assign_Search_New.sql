CREATE PROCEDURE [Beta_usp_Candidate_Assign_Search_New]
--==========================================
--	Author		: Haresh Kyada
--	Updated On	: 19/10/2018
--	Description	: Fetch Basic Details for Candidate...
--	Parameters	: 
/*
		  Exec [Beta_usp_Candidate_Assign_Search_New] 
			 @CompanyID  = 1
			 ,@OrderBy  = 'ProfileUpdatedOn'
			 ,@SortBy  = 'DESC'
			 ,@SearchString = '"system admin" and Software'
			 ,@Zipcode = ''
			 ,@USERID = 108

		  Exec [Beta_usp_Candidate_Assign_Search] 1,50,'""',NULL,NULL,NULL,12,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,1081,46061,1,'ProfileUpdatedOn','DESC'

SrNo	UpdatedDate			UpdateBy				DESC
1		24-July-2023		Sandip patel			Get only Old record value from Experience Table. Duplicate Records was showing in Candidate list. 
*/
--==================================================================
--DECLARE	
    @PageNo INT				 = 1
	,@PageSize INT				 = 20 
	,@SearchString VARCHAR(2000)	 = '""'
	,@ZipCode VARCHAR(20)		 = NULL
	,@Miles INT				 = 5
	,@States VARCHAR(500)		 = NULL
	,@PortalID INT				 = NULL
	,@FlagID INT				 = NULL
	,@ResumePostedStart DATETIME	 = NULL
	,@ResumePostedEnd DATETIME	 = NULL
	,@MinSalary DECIMAL(9,2)		 = NULL
	,@MaxSalary DECIMAL(9,2)		 = NULL
	,@Experiences VARCHAR(20)	 = NULL
	,@IsRecentlySub BIT			 = 0
	,@IsHired BIT				 = 0
	,@IsTSC BIT				 = 0  -------IsRAR 
	,@UserID INT				 = 0
	,@RequirementID INT = 0
	,@CompanyID TINYINT			 = 1
	,@OrderBy VARCHAR(50)		 = 'ProfileUpdatedOn'
	,@SortBy VARCHAR(5)			 = 'DESC'
AS
BEGIN
	BEGIN TRY
		BEGIN
			SET NOCOUNT ON;
			--=================DELETE TEMP===========================
			--Delete Temp if Exists
			IF OBJECT_ID('tempdb..#Candidate') IS NOT NULL
				BEGIN
					DROP TABLE #Candidate
				END 

			--Delete Temp if Exists
			IF OBJECT_ID('tempdb..#tmpZip') IS NOT NULL
				BEGIN
					DROP TABLE #tmpZip
				END 
		 
			CREATE TABLE #tmpZip (ZIPCodeID	INT,Latitude DECIMAL,Longitude	DECIMAL,Miles DECIMAL)
		
			--==================================================
			IF @ResumePostedStart = ''
				BEGIN
					SET @ResumePostedStart =NULL
				END
			DECLARE @cnt INT = 1, @RoleID INT = (SELECT TOP 1 RoleID FROM UserMaster WITH(NOLOCK) WHERE UserID=@UserID), @FirstRec INT = 1

			--===========Find miles/distance from req to candidate. @zipcode lat long
			DECLARE @OLat FLOAT,@OLong FLOAT,@IsRemote BIT, @StartLatitude FLOAT, @StartLongitude FLOAT	
			--===========================================

			SELECT @FirstRec = (@PageNo - 1) * @PageSize
			IF (@OrderBy is null or @OrderBy='')
				BEGIN
					SET @OrderBy='ProfileUpdatedOn'
				END

			--=========================================

			SELECT @OLat=zm.Latitude
			,@OLong=zm.Longitude ,@IsRemote=ISNULL(rm.IsRemoteLocation,0)
			--,@ZipCode=CASE WHEN (@ZipCode IS NULL OR @ZipCode='') THEN ZM.ZipCode 
			--	ELSE @ZipCode END
			FROM RequirementMaster rm
			INNER JOIN RequirementLocation RL WITH (NOLOCK) 
				ON RL.RequirementID = RM.RequirementID
			INNER JOIN AddressMaster AM WITH (NOLOCK) 
				ON am.AddressID=RL.AddressID
			INNER JOIN ZIPCodeMaster ZM WITH (NOLOCK) 
				ON AM.ZIPCodeID=ZM.ZIPCodeID
			WHERE rm.RequirementID=@RequirementID

			DECLARE @GEO1 GEOGRAPHY
			--==================================================
			IF (@ZipCode != '' AND @ZipCode IS NOT NULL )
				BEGIN						
					
					SELECT @StartLatitude = Latitude,@StartLongitude = Longitude
						FROM Zipcodemaster WITH (NOLOCK)
						WHERE ZipCode = @ZipCode
										
					SET @geo1= GEOGRAPHY::Point(@StartLatitude, @StartLongitude, 4326)
					
					INSERT INTO #tmpZip(ZIPCodeID,Latitude,Longitude,Miles)
					SELECT ZIPCodeID
					    ,Latitude
					    ,Longitude
					    ,ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(Latitude,0),ISNULL(Longitude,0), 4326)))/ 1609.344, 2) AS Miles  
					FROM ZIPCodeMaster  WITH(NOLOCK) 
						WHERE CompanyID=@CompanyID
						 AND ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(Latitude,0),ISNULL(Longitude,0), 4326)))/ 1609.344, 2) <= @MILES
				END
			 
			--========================================================================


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
 			
			--==============Insert into Search Query log Table.==================================================
			DECLARE  @Assign_SearchQueryLogId TABLE (Assign_SearchQueryLogId INT)

			INSERT INTO @Assign_SearchQueryLogId(Assign_SearchQueryLogId)	
			EXEC [dbo].[usp_IU_SearchQueryLog] 
				@SearchQueryLogId  = 0,
				@StoredProcName  = 'Beta_usp_Candidate_Assign_Search',
				@SearchString = @SearchString,
				@UserID = @UserID
				
				    
			CREATE TABLE #Candidate (CandidateID INT)
			--===first insert all candidate in temp===
			IF @RoleID IN(19,20)
				BEGIN
					SET @PortalID=12 --(SOURCEVETS(VIA QUEST) PORTAL ID)
				END 

			--==============Insert into Temp Table.==================================================

			IF @IsHired = 1 -- == Search In hired only CandidateMaster Table
				BEGIN
				    IF @IsTSC > 0 AND @PortalID > 0 
					   BEGIN

						   INSERT INTO  #Candidate
						   SELECT DISTINCT CM.CandidateID
						   FROM CandidateMaster CM WITH (NOLOCK)  
						   INNER JOIN Beta_vw_HiredCandidateList hc  WITH(NOLOCK) 
							   ON hc.CandidateID = CM.CandidateID
						   WHERE CM.CompanyID=@CompanyID
						    AND CM.IsRAR = 1
							 AND EXISTS(SELECT 1 FROM CandidatePortal CP WITH (NOLOCK)  
										    WHERE PortalNameID= @PortalID
											    AND CompanyID = @CompanyID
											    AND CP.CandidateID = CM.CandidateID)
					   END
				    ELSE IF @IsTSC = 0 AND @PortalID > 0 
					   BEGIN
						   INSERT INTO  #Candidate
						   SELECT DISTINCT CM.CandidateID
						   FROM CandidateMaster CM WITH (NOLOCK)  
						   INNER JOIN Beta_vw_HiredCandidateList hc  WITH(NOLOCK) 
							   ON hc.CandidateID = CM.CandidateID
						   WHERE CM.CompanyID=@CompanyID
							 AND EXISTS(SELECT 1 FROM CandidatePortal CP WITH (NOLOCK)  
										    WHERE PortalNameID= @PortalID
											    AND CompanyID = @CompanyID
											    AND CP.CandidateID = CM.CandidateID)
					   END
				    ELSE IF @IsTSC > 0 AND @PortalID = 0 
					   BEGIN
						   INSERT INTO  #Candidate
						   SELECT DISTINCT CM.CandidateID
						   FROM CandidateMaster CM WITH (NOLOCK)  
						   INNER JOIN Beta_vw_HiredCandidateList hc  WITH(NOLOCK) 
							   ON hc.CandidateID = CM.CandidateID
						   WHERE CM.CompanyID=@CompanyID
						    AND CM.IsRAR = 1

					   END
				    ELSE IF @IsTSC = 0 AND @PortalID = 0 
					   BEGIN
						   INSERT INTO  #Candidate
						   SELECT DISTINCT CM.CandidateID
						   FROM CandidateMaster CM WITH (NOLOCK)  
						   INNER JOIN Beta_vw_HiredCandidateList hc  WITH(NOLOCK) 
							   ON hc.CandidateID = CM.CandidateID
						   WHERE CM.CompanyID=@CompanyID
					   END

				END
			ELSE
				BEGIN
					  IF @IsTSC > 0 AND @PortalID > 0 
					   BEGIN 				
						   INSERT INTO #Candidate(CandidateID)	
						   SELECT DISTINCT CM.CandidateID
							   FROM CandidateMaster CM WITH (NOLOCK)
						   WHERE CM.CompanyID=@CompanyID
							   AND NOT EXISTS(SELECT 1 FROM Beta_vw_HiredCandidateList hc  WITH(NOLOCK) Where hc.CandidateID = CM.CandidateID)
						   AND ((@IsTSC = 0 and 1 = 1)  
								OR 
							   (@IsTSC > 0 AND CM.IsRAR = 1))
						   AND ((@PortalID = 0 and 1 = 1)  
								OR 
							   (@PortalID > 0 AND EXISTS(SELECT 1 FROM CandidatePortal CP WITH (NOLOCK)  
										    WHERE PortalNameID= @PortalID
											    AND CompanyID = @CompanyID
											    AND CP.CandidateID = CM.CandidateID)))  	  
					   END
				    ELSE IF @IsTSC = 0 AND @PortalID > 0 
					   BEGIN
						   INSERT INTO #Candidate(CandidateID)	
						   SELECT DISTINCT CM.CandidateID
							   FROM CandidateMaster CM WITH (NOLOCK)
						   WHERE CM.CompanyID=@CompanyID
							   AND NOT EXISTS(SELECT 1 FROM Beta_vw_HiredCandidateList hc  WITH(NOLOCK) Where hc.CandidateID = CM.CandidateID)
						   AND EXISTS(SELECT 1 FROM CandidatePortal CP WITH (NOLOCK)  
										    WHERE PortalNameID= @PortalID
											    AND CompanyID = @CompanyID
											    AND CP.CandidateID = CM.CandidateID)  
					   END
				    ELSE IF @IsTSC > 0 AND @PortalID = 0 
					   BEGIN
						   INSERT INTO #Candidate(CandidateID)	
						   SELECT DISTINCT CM.CandidateID
							   FROM CandidateMaster CM WITH (NOLOCK)
						   WHERE CM.CompanyID=@CompanyID
							   AND NOT EXISTS(SELECT 1 FROM Beta_vw_HiredCandidateList hc  WITH(NOLOCK) Where hc.CandidateID = CM.CandidateID)
						   AND CM.IsRAR = 1
					   END
				    ELSE IF @IsTSC = 0 AND @PortalID = 0 
					   BEGIN
						   INSERT INTO #Candidate(CandidateID)	
						   SELECT DISTINCT CM.CandidateID
							   FROM CandidateMaster CM WITH (NOLOCK)
						   WHERE CM.CompanyID=@CompanyID
							   AND NOT EXISTS(SELECT 1 FROM Beta_vw_HiredCandidateList hc  WITH(NOLOCK) Where hc.CandidateID = CM.CandidateID)
					   END
				END
			--====end of insert temp================
		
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
							
								INSERT INTO  #Candidate
								SELECT DISTINCT cf.CandidateID
								FROM CandidateFlag cf WITH (NOLOCK)  
									WHERE FlagID in(4,5,8,9,11,17,18,19)
										AND CompanyID=@CompanyID
										AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = cf.CandidateID)
										
							END
						ELSE
							BEGIN
								SET @cnt=@cnt+1
							
								INSERT INTO  #Candidate
								SELECT DISTINCT CandidateID
								FROM CandidateFlag cf WITH (NOLOCK)  
									WHERE FlagID in(4,5,9,17,18,19)
										AND CompanyID=@CompanyID
										AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = cf.CandidateID)
							END
						END
					ELSE
						BEGIN
							SET @cnt=@cnt+1
						
							INSERT INTO  #Candidate
							SELECT DISTINCT CF.CandidateID
  							FROM CandidateFlag cf WITH (NOLOCK)  
  								WHERE FlagID = @FlagID 
  									AND CompanyID=@CompanyID	
  									AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = cf.CandidateID)					
									AND (( @FlagID in (14,8,11,4)  AND 1=1)
											 OR (@FlagID not in (14,8,11,4)  
											 AND NOT EXISTS(Select 1 from CandidateFlag cf1 WITH (NOLOCK) where cf1.FlagID in (14,8,11,4)  
													   and  cf.CandidateID = cf1.CandidateID)))			
						END
				END
				
			
			----======Search By Recently Submission ================================
			IF @IsRecentlySub=1
				BEGIN
					SET @cnt=@cnt+1
					
					INSERT INTO  #Candidate									
					SELECT CandidateID	FROM Selection S WITH (NOLOCK)
						INNER JOIN MultipleSelection MS WITH (NOLOCK) ON Ms.SelectionID = s.SelectionID
						WHERE ms.ActionTaken > 2
							AND ms.ActionTakenDate BETWEEN DATEADD(MONTH, - 1, GETDATE())
							AND GETDATE()
							AND s.CompanyID=@CompanyID		
							AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = S.CandidateID)					
											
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

					IF OBJECT_ID('tempdb..#TmpExp') IS NOT NULL
						  BEGIN
							 DROP TABLE #TmpExp;
						  END;
					   CREATE TABLE #TmpExp
					   (ID    INT,
					    DATA  INT,
					    MinVl INT,
					    MaxVl INT
					   );
					   INSERT INTO #TmpExp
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
					
					  
					 

					INSERT INTO  #Candidate
					SELECT DISTINCT CR.CandidateID
					FROM ExperienceDetail ed WITH(NOLOCK)
						INNER JOIN ResumeExperiences RS WITH(NOLOCK) 
							ON rs.ExperiencesID=ed.ExperiencesID
						INNER JOIN CandidateResume cr WITH(NOLOCK) 
							ON cr.ResumeID=rs.ResumeID
							WHERE  ed.CompanyID=@CompanyID
							AND EXISTS
								    (
									   SELECT 1
									   FROM #TmpExp
									   WHERE ed.TotalYears >= MinVl
										    AND ed.TotalYears <= MaxVl
								    )
							 AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = CR.CandidateID);

							 				
				END
			----===END OF EXPERIENCES

			----====ZIPCODES AND MILES RADIUS======================
			IF (@Zipcode <> 0 AND @Zipcode <> '' AND @ZipCode IS NOT NULL)
				BEGIN
					SET @cnt=@cnt+1

					--==Add Condition for @Mile is Zero then handle minimum Miles = 5
					IF (@Miles = '' OR @Miles IS NULL OR @Miles = 0)
						BEGIN
							SET @Miles = 5
						END
					SELECT @StartLatitude = Latitude,@StartLongitude = Longitude
						FROM Zipcodemaster WITH (NOLOCK)
						WHERE ZipCode = @Zipcode

					--SET @LongitudeRange = @Miles / (((COS(@StartLatitude * PI() / 180) * 6076.0) / 5280.0) * 60)
					--SET @LatitudeRange = @Miles / 69.045454545454545454545454545455
					--SET @HighLatitude = @StartLatitude + Sqrt(@Miles * @Miles / 4766.8999155991)
					--SET @LowLatitude = 2 * @StartLatitude - @HighLatitude
					--SET @HighLongitude = (@StartLongitude + Sqrt(@Miles * @Miles / (4784.39411916406 * Cos(2 * @StartLatitude / 114.591559026165) * Cos(2 * @StartLatitude / 114.591559026165))))
					--SET @LowLongitude = 2 * @StartLongitude - @HighLongitude

					SET @OLat = @StartLatitude -- If user want to search additional location of the req.  June 21, 2017 - V.S.
					SET @OLong = @StartLongitude -- If user want to search additional location of the req.  June 21, 2017 - V.S.


					--==EXCLUDES CANDIDATE WHO IS NOT ON ZIPCODE AND MILES RANGE
					INSERT INTO  #Candidate
					SELECT CandidateID
						FROM CandidateContactTxn CM WITH (NOLOCK)  
							INNER JOIN AddressMaster AM WITH (NOLOCK) 
								ON AM.AddressID=CM.AddressID
							--INNER JOIN ZIPCodeMaster ZM WITH (NOLOCK)  
							--	ON  ZM.ZIPCodeID=AM.ZIPCodeID
							INNER JOIN #tmpZip xx on xx.ZIPCodeID=AM.ZIPCodeID
							WHERE--xx.Miles<=@Miles
								--ZM.Longitude BETWEEN @LowLongitude
								--AND @HighLongitude
								--AND ZM.Latitude BETWEEN @LowLatitude
								--AND @HighLatitude
								CM.CompanyID=@CompanyID
								AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = CM.CandidateID)

									  UNION				 
						  SELECT DISTINCT CRLCM.CandidateID FROM CandidateRelocation CRLCM WITH(NOLOCK) 
								    INNER JOIN StateMaster SMS WITH(NOLOCK)
									   ON SMS.StateID = CRLCM.StateID
								    INNER JOIN CityMaster CM WITH(NOLOCK) 
									   ON SMS.StateID = CM.StateID
								    INNER JOIN ZIPCodeMaster ZM WITH(NOLOCK) 
									   ON CM.CityID = ZM.CityID
								    WHERE ZIPCode = @ZipCode 
									   AND CRLCM.CompanyID=@CompanyID
									   AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = CRLCM.CandidateID)

									  UNION				 
						  SELECT DISTINCT CRLCM.CandidateID FROM CandidateRelocation CRLCM WITH(NOLOCK) 
								    INNER JOIN CityMaster SMS WITH(NOLOCK)
									   ON SMS.CityID = CRLCM.CityID
								    INNER JOIN ZIPCodeMaster ZM WITH(NOLOCK) 
									   ON SMS.CityID = ZM.CityID
								    WHERE ZIPCode = @ZipCode
									   AND CRLCM.CompanyID=@CompanyID
									   AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = CRLCM.CandidateID)



				END
			----=-==END OF ZIPCODE AND MILES======================================

			----===EXCLUDE CANDIDATE NOT IN THIS STATE
			IF @States IS NOT NULL AND @States <> ''
				BEGIN
					SET @cnt=@cnt+1

					INSERT INTO #Candidate					
						SELECT CRLSM.CandidateID FROM CandidateRelocation CRLSM WITH(NOLOCK) 
							INNER JOIN StateMaster SM WITH (NOLOCK) 
								ON SM.StateID=CRLSM.StateID
							WHERE SM.StateName IN (Select Data from dbo.Split(@States,','))
								AND CRLSM.CompanyID=@CompanyID
								AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = CRLSM.CandidateID)

						UNION 
						SELECT CRLCM.CandidateID FROM CandidateRelocation CRLCM WITH(NOLOCK) 
							INNER JOIN CityMaster City WITH (NOLOCK) 
								ON City.CityID=CRLCM.CityID
							WHERE City.CityName IN (Select Data from dbo.Split(@States,','))
								AND CRLCM.CompanyID=@CompanyID
								AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = CRLCM.CandidateID)

					
				END
			
			----==END OF CANDIDATE FROM STATES

			----==EXCLUDE CANDIDATE WHO IS NOT RESUME UPDATE DATE RANGE
			IF (@ResumePostedStart IS NOT NULL )
				BEGIN	
					SET @cnt=@cnt+1

					IF (@ResumePostedEnd IS NULL OR @ResumePostedEnd = '')
						BEGIN
							SET @ResumePostedEnd = GETDATE()				
						END

					   INSERT INTO  #Candidate
					   SELECT DISTINCT CandidateID FROM CandidateResume CR WITH(NOLOCK)
							 WHERE CR.CreatedDate BETWEEN @ResumePostedStart AND @ResumePostedEnd
								AND CR.CompanyID=@CompanyID
								AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = CR.CandidateID)

						
				END

			----END OF CANDIDATE RESUME UPDATE DATE RANGE

			----===EXCLUDE CANDIDATE NOT IN THIS SALARY RANGE
			IF @MinSalary IS NOT NULL  AND @MinSalary<>0
				BEGIN
					SET @cnt=@cnt+1

					IF @MaxSalary IS NULL OR @MaxSalary=0
						BEGIN
							SET @MaxSalary=999999
						END

					INSERT INTO  #Candidate
					SELECT DISTINCT CandidateID FROM CandidateSalary CS WITH(NOLOCK)
						WHERE CS.MinSalary>=@MinSalary AND CS.MaxSalary<=@MaxSalary						
							AND CS.CompanyID=@CompanyID
								AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = CS.CandidateID)

				END
			
			----===SEARCH KEYWORDS STRING===========================================
			IF @SearchString IS NOT NULL AND @SearchString <> '' AND @SearchString <> '""'
				BEGIN
					SET @cnt=@cnt+1
					
					INSERT INTO  #Candidate
					SELECT CandidateID FROM CandidateResume CR WITH (NOLOCK)  WHERE CONTAINS(ResumeContent, @SearchString)
								AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = CR.CandidateID)
					   
					UNION
					SELECT CCT.CandidateID
						FROM CandidateContactTxn  CCT WITH (NOLOCK)
							INNER JOIN AddressMaster AM With (NOLOCK) on AM.AddressID = CCT.AddressID
							INNER JOIN ZIPCodeMASter With (NOLOCK)  ON ZIPCodeMASter.ZIPCodeID = Am.ZIPCodeID
						WHERE  CONTAINS(ZIPCode, @SearchString)
							AND CCT.CompanyID=@CompanyID
							AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = CCT.CandidateID)

					UNION
					SELECT CandidateID FROM CandidateMaster CAM WITH (NOLOCK) 
						WHERE CONTAINS((Email,FirstName,LastName,Home,Fax,Mobile,Work,WorkExt), @SearchString)
							AND CompanyID=@CompanyID
							AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = CAM.CandidateID)

					
					UNION
					SELECT CandidateID FROM vw_CandidateBasicSearch CBS WITH (NOLOCK)  WHERE CONTAINS(CBS.CandidateName, @SearchString)
								AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = CBS.CandidateID)
						  
					
					UNION
					SELECT CandidateID FROM CandidateAdditionalEmail CAE WITH (NOLOCK)  WHERE CONTAINS(AdditionalEmail, @SearchString)
						AND CompanyID=@CompanyID
						AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = CAE.CandidateID)


				END

			--====================================================================
			--Delete Temp if Exists
			IF OBJECT_ID('tempdb..#FinalCandidateList') IS NOT NULL
				BEGIN
					DROP TABLE #FinalCandidateList
				END 
			 CREATE TABLE #FinalCandidateList (ID INT IDENTITY(1,1), CandidateID INT, TotalCNT INT, 
			 --CONSTRAINT [PK_#FinalCandidateList] PRIMARY KEY CLUSTERED 
				--				    (
				--					    ID ASC
				--				    )
								    )	 
			----==================================================================

			--REMOVE Duplicate 		
				
			;WITH CandidateIDs  AS 
			(
				SELECT ROW_NUMBER() OVER(PARTITION BY tt.CandidateID ORDER BY tt.CandidateID) RN, 
				tt.CandidateID 
				FROM #Candidate tt
				    WHERE NOT EXISTS
					  (SELECT 1
						  FROM CandidateNotRehireable c WITH (NOLOCK) 
						  INNER JOIN CandidateNotRehireableTxn CNR WITH (NOLOCK) 				
							  ON c.CandidateNotRehireableID = CNR.CandidateNotRehireableID  
						  INNER JOIN RequirementMaster  RM WITH (NOLOCK) 
							  ON RM.ClientID = CNR.ClientID 				
						  WHERE RM.RequirementID = @RequirementID
						  AND C.CandidateID = TT.CandidateID
					  )
				   AND NOT EXISTS (SELECT 1 FROM Selection S WITH(NOLOCK) WHERE S.RequirementID=@RequirementID AND S.CandidateID= TT.CandidateID)

			)
			INSERT INTO #FinalCandidateList(CandidateID, TotalCNT)
			Select C.CandidateID, Count(1) OVER() from CandidateIDs C
				    INNER JOIN CandidateMaster CM1 WITH (NOLOCK) ON C.CandidateID = CM1.CandidateID
				    LEFT JOIN candidateCONtacttxn CCT1 WITH (NOLOCK) ON CM1.CandidateID = CCT1.candidateID				
				    LEFT JOIN Beta_vw_AddressDetail AM1 WITH (NOLOCK) ON AM1.addressID = CCT1.addressID
				    LEFT JOIN #tmpZip zip1 ON zip1.ZIPCodeID=AM1.ZIPCodeID 
			WHERE C.RN = @cnt
				    AND ((@FlagID > 0 and 1=1)
						  OR
						  (@FlagID = 0 AND  NOT EXISTS
						  (Select 1 from CandidateFlag CF WITH (NOLOCK)  
						    WHERE CF.FlagID IN (8,11,14) AND CF.CandidateID=C.CandidateID
						  )))
					--AND (((@Miles IS NULL OR @Miles = 0) AND 1=1) OR 
					--	( @Miles > 0 AND Miles<= @Miles))
			ORDER BY 
				CASE 
					WHEN @OrderBy = 'Email'
						AND @SortBy = 'ASC'
						THEN Email
					END ASC
				,CASE 
					WHEN @OrderBy = 'Email'
						AND @SortBy = 'DESC'
						THEN Email
					END DESC
				,CASE 
					WHEN @OrderBy = 'FirstName'
						AND @SortBy = 'ASC'
						THEN FirstName
					END ASC
				,CASE 
					WHEN @OrderBy = 'FirstName'
						AND @SortBy = 'DESC'
						THEN FirstName
					END DESC			
				,CASE 
					WHEN @OrderBy = 'ProfileUpdatedOn'
						AND @SortBy = 'ASC'
						THEN cm1.ProfileUpdatedOn
					END ASC
				,CASE 
					WHEN @OrderBy = 'ProfileUpdatedOn'
						AND @SortBy = 'DESC'
						THEN cm1.ProfileUpdatedOn
					END DESC
				,CASE 
					WHEN @OrderBy = 'Miles'
						AND @SortBy = 'ASC'
						THEN ZIP1.Miles
					END ASC
				,CASE 
					WHEN @OrderBy = 'Miles'
						AND @SortBy = 'DESC'
						THEN ZIP1.Miles			
					END DESC
			OFFSET @FirstRec Rows
			FETCH NEXT @PageSize Rows ONLY
			OPTION (RECOMPILE);
					


			 ----Select * from #FinalCandidateList
			 ---==================================================================

			 
			SELECT  CM.CandidateID
				,ISNULL(NULLIF(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),Email)AS CandidateName				
				,AM.ZIPCode
				,AM.MainAddress
				,CM.Email
				--,CM.Home
				--,CM.Mobile				
				--,CM.Work
				,Home=CASE WHEN CF.candidateID>0 THEN  'XXX-XXX-' + RIGHT(CM.Home,4) ELSE CM.Home END
				,Mobile=CASE WHEN CF.candidateID>0 THEN 'XXX-XXX-' + RIGHT(CM.Mobile,4) ELSE CM.Mobile END
				,Work=CASE WHEN CF.candidateID>0 THEN 'XXX-XXX-' + RIGHT(CM.Work,4) ELSE CM.Work END
				
				,CM.CreatedDate
				,cand.SubmissionHistory
				,FLAGS.IsHotListed
				,FLAGS.IsDNC
				,CM.VerifiedByEmail
				,cm.ProfileUpdatedOn
				,CJT.JobTypes AS JobType
				,cm.Relocation
				,vm.VisaName
				,TotalYears = (Select top 1 TotalYears from ResumeExperiences RE WITH (NOLOCK) 
								LEFT JOIN ExperienceDetail ED WITH (NOLOCK) ON ED.ExperiencesID = RE.ExperiencesID
								 Where RE.ResumeID = CR.ResumeID Order by ExperienceDetailID ASC)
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
				,PreferredCity = STUFF((SELECT ', ' + RCityM.CityName FROM CandidateRelocation CRL 
					LEFT JOIN CityMaster RCityM WITH (NOLOCK) ON RCityM.CityID = CRL.CityID
						WHERE CRL.CandidateID = ttt.CandidateID
						FOR XML PATH ('')),1,2,'')
				,PreferredState = STUFF((SELECT ', ' + RSM.StateName FROM CandidateRelocation CRL 
					LEFT JOIN StateMaster RSM WITH (NOLOCK) ON  RSM.StateID = CRL.StateID 
						WHERE CRL.CandidateID = ttt.CandidateID
						FOR XML PATH ('')),1,2,'')
				,TestName
				,QuestionsCorrect
				,ElapsedTime
				,PercentCorrect
				,PercentileRanking
				,GlobalAverage
				,CandidateLoc=CONCAT( AM.Latitude, ',',AM.Longitude)
				,RequirmentLoc=CONCAT( @OLat,',',@OLong )
				,Miles=ROUND(ISNULL(zip.Miles,0), 2)
				,TotalCNT AS TotalCount 
				FROM #FinalCandidateList  ttt 
				INNER JOIN CandidateMaster CM WITH (NOLOCK) on cm.CandidateID=ttt.CandidateID
				LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
				LEFT JOIN candidateCONtacttxn CCT WITH (NOLOCK) ON CM.CandidateID = CCT.candidateID				
				LEFT JOIN Beta_vw_AddressDetail AM WITH (NOLOCK) ON AM.addressID = CCT.addressID
				LEFT JOIN #tmpZip zip ON zip.ZIPCodeID=AM.ZIPCodeID
				LEFT JOIN CandidateVisa cv WITH (NOLOCK) ON cv.CandidateID = CM.CandidateID
				LEFT JOIN VisaMaster VM WITH (NOLOCK) ON vm.VisaID = cv.VisaID
				--LEFT JOIN ResumeExperiences RE WITH (NOLOCK) ON RE.ResumeID = CR.ResumeID
				--LEFT JOIN ExperienceDetail ED WITH (NOLOCK) ON ED.ExperiencesID = RE.ExperiencesID
				--LEFT JOIN ExperienceJobTitle EJT WITH (NOLOCK) ON EJT.ExperienceDetailID = ED.ExperienceDetailID
				LEFT JOIN CandidateSalary CS WITH (NOLOCK) ON cs.CandidateID = cm.CandidateID
				LEFT JOIN dbo.Beta_vw_CandidateJobTypes CJT WITH (NOLOCK) ON CJT.CandidateID = CM.CandidateID
				LEFT JOIN Beta_vw_FlagCandidateList CF WITH (NOLOCK)
					ON CF.CandidateID = ttt.CandidateID
				LEFT OUTER JOIN ( SELECT s.CandidateID ,COUNT(1) AS SubmissionHistory
						FROM Selection S WITH (NOLOCK)
							INNER JOIN MultipleSelection MS WITH (NOLOCK) ON s.SelectionID = MS.SelectionID
						WHERE ms.ActionTaken>=3
						GROUP BY s.CandidateID
					) AS cand ON cand.CandidateID = CM.CandidateID
				LEFT JOIN (SELECT CandidateID
							,SUM(CASE WHEN cfg.Flagid=5 THEN 1 ELSE 0 END) IsHotListed
							,SUM(CASE WHEN cfg.Flagid=14 THEN  1 ELSE 0 END) IsDNC
						FROM CandidateFlag cfg WITH (NOLOCK)
                        WHERE  cfg.FlagID IN( 5,14) 
						GROUP BY cfg.CandidateID
						) FLAGS on FLAGS.CandidateID=cm.CandidateID
				LEFT OUTER JOIN (	--addedd for Kenexa result visual display				
					SELECT CandidateID, TestName,QuestionsCorrect,ElapsedTime,PercentCorrect,PercentileRanking,GlobalAverage
					 ,ROW_NUMBER() OVER (PARTITION BY CandidateID ORDER BY TestDate DESC) AS row_num
						FROM CandidateTestResult WITH(NOLOCK)
					) AS KenexaResult
						ON KenexaResult.row_num = 1
						AND cm.CandidateID = KenexaResult.CandidateID --end for Kenexa result visual display		
				ORDER BY TTT.ID

			DROP TABLE #Candidate
			DROP TABLE #tmpZip
			DROP TABLE #FinalCandidateList

		  	UPDATE SearchQueryLog WITH(UPDLOCK) 
				SET ComplationDate = Getdate() 
				Where SearchQueryLog.SearchQueryLogId in (Select Assign_SearchQueryLogId FROM @Assign_SearchQueryLogId );


			SET NOCOUNT OFF;
		END
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
		UPDATE SearchQueryLog WITH(UPDLOCK) 
			SET ComplationDate = Getdate() 
			 Where SearchQueryLog.SearchQueryLogId in (Select Assign_SearchQueryLogId FROM @Assign_SearchQueryLogId );
	END CATCH;
END
/****** Object:  StoredProcedure [dbo].[Beta_usp_Candidate_BasicDetails]    Script Date: 12/10/2019 7:36:34 AM ******/
SET ANSI_NULLS ON

GO

