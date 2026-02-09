
CREATE PROCEDURE[usp_SC_GetAll_Requirement_Filter]    
--=============================================    
--Author  : Haresh Kyada    
--Create date : OCT 04 2024
--Description : Search Requirements    

--Update History :-    
------------------------------------------------------------------------------------------------------    
--SrNo.                        UpdatedDate                    UpdatedBy                     Description    
/*    
    
EXEC [dbo].[usp_SC_GetAll_Requirement_Filter]    
@PageNo                   = 1,    
@PageSize                 = 20,    
@IsAllRequirement         = 1,    
@SearchString             = '""',    
@ClientID                 = NULL,    
@VMSManagerID             = NULL,    
@StatusID                 = 1,    
@StartDate                = NULL,    
@EndDate                  = NULL,    
@StateID                  = NULL,    
@UserID                   = 1516,    
@AccountTypeID            = 1,    
@RoleID                   = 8,    
@AccountManagerID         = NULL,    
@TeamLeadID               = NULL,    
@RecruiterID              = NULL,    
@OnlyPipelineRequirement  = 0,    
@PipelineStatusID         = NULL,    
@IsRAR                    = 0,    
@IsVetsRequirement        = 0,    
@IsJobPostOnZipRecruiter  = 0,    
@OrderBy                  = 'RequirementID',    
@SortBy                   = 'DESC',    
@CompanyID                = 1,    
@SDMID       = null,    
@ClientIDs      = NULL    
,@FromAdminHeader    = 0,    
@IsJobRemote     = 0,    
@RangamCategoryIDs    = NULL,     
@ClientCategory     = NULL,     
@DSDID       = null,    
@ZipCodeID      = NULL      
,@Miles       = NULL    
,@CountryID      = null    
     
DECLARE    
  */    
    
@PageNo INT=1    
,@PageSize INT=20    
,@IsAllRequirement BIT=NULL    
,@SearchString VARCHAR(1500)='""'    
,@ClientID INT =NULL    
,@VMSManagerID INT=NULL    
,@StatusID INT= 0    
,@StartDate DATETIME=NULL    
,@EndDate DATETIME=NULL    
,@StateID INT=NULL    
,@UserID INT=0    
,@AccountTypeID INT=NULL    
,@RoleID INT=0    
,@AccountManagerID INT=NULL    
,@TeamLeadID INT=NULL    
,@RecruiterID INT=NULL    
,@OnlyPipelineRequirement BIT=0    
,@PipelineStatusID BIT=NULL    
,@IsRAR BIT=0    
,@IsVetsRequirement BIT=0    
,@IsJobPostOnZipRecruiter BIT=0    
,@OrderBy VARCHAR(50)='RequirementID'    
,@SortBy  VARCHAR(5)='DESC'    
,@CompanyID  TINYINT=1    
,@SDMID INT =0    
,@ClientIDs VARCHAR(2000)=NULL    
,@FromAdminHeader BIT=0    
,@IsJobRemote BIT=0    
,@RangamCategoryIDs VARCHAR(2000)=NULL 
,@ClientCategory VARCHAR(2000)=NULL    
,@DSDID INT=0    
,@ZipCodeID INT=0 
,@Miles INT=0    
,@CountryID INT=0    
,@StatusIDs VARCHAR(2000)=NULL    
,@IsPriorityHigh BIT = 0   
,@ZeroSubmissionRequirement BIT=0   
  
AS    
     BEGIN    
         BEGIN TRY    
         SET NOCOUNT ON;    
    
			DECLARE @RangamCareerURL varchar(250)=NULL;              
			SET @RangamCareerURL=( Select Keyvalue from appconfig where KeyText='RangamCareer.IndexingAPI.SiteURL' and CompanyID=@CompanyID)+'jobs/jobdetails/';              
            DECLARE @FirstRec INT, 
				@SCNT INT= 1; --, @IsVetsRequirementUser bit = 0                  
            IF @StartDate IS NULL  OR @StartDate = ''
                 BEGIN              
                     SET @StartDate = DATEADD(Year, -5, GETDATE()); ------   Sandip Patel -- Edited last 3 month  - on 3 nov 2022              
                 END;              
            IF @EndDate IS NULL OR @EndDate = ''              
                BEGIN              
                     SET @EndDate = GETDATE();              
                 END;
              
		IF @CountryID IS NULL
			BEGIN              
				SET @CountryID  = 0              
			END
             
		SET @EndDate=DATEADD(ms, 86399997,@EndDate)

		SELECT @FirstRec = (@PageNo - 1) * @PageSize;              
                   
		IF OBJECT_ID('tempdb..#BasicSearchRequirement')IS NOT NULL
			BEGIN              
				DROP TABLE #BasicSearchRequirement;              
			END
			
		IF OBJECT_ID('tempdb..#BasicSearchRequirementID')IS NOT NULL
			BEGIN              
				DROP TABLE #BasicSearchRequirementID;              
			END          
           
		IF OBJECT_ID('tempdb..#TempRequirementIDs')IS NOT NULL
			BEGIN              
				DROP TABLE #TempRequirementIDs;              
			END        
              
        CREATE TABLE #BasicSearchRequirement(RequirementID INT,Cnt int );              
        CREATE TABLE #BasicSearchRequirementID(RequirementID INT,cnt int);              
           
		DECLARE @Inhouse INT =0              
		DECLARE @InHouseClientID INT=110              
		
		SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK)
		INNER JOIN UserPermission UM WITH(NOLOCK)              
			ON UM.PermissionID=P.PermissionID               
		WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@UserID
               
		----=============================================================
			--Insert all requirement defulate based on country ,and client and client account type
			----=============================================================
		INSERT INTO #BasicSearchRequirement(RequirementID,Cnt)
		SELECT DISTINCT RM.RequirementID,1              
		FROM RequirementMaster RM WITH (NOLOCK)    
		INNER JOIN ClientMaster CM WITH(NOLOCK) 
			ON CM.ClientID=RM.ClientID
		LEFT JOIN RequirementDates RD WITH (NOLOCK) 
			ON RD.RequirementID = RM.RequirementID    
		WHERE RM.CompanyID = @CompanyID              
			AND ((@Inhouse>0 AND 1=1) OR (@Inhouse=0 AND RM.ClientID<>@InHouseClientID))              
			AND ((@CountryID > 0 and RM.CountryID = @CountryID) OR (@CountryID = 0 and 1 = 1)) 
			AND CM.ClientAccountTypeID = @AccountTypeID
			AND CONVERT(DATE, isnull(RD.ModifiedDate, isnull(rm.ModifiedDate, rm.CreatedDate)))
				BETWEEN CONVERT(DATE, @StartDate) AND CONVERT(DATE, @EndDate)    
        
	 
		IF @OnlyPipelineRequirement>0
			BEGIN
				IF @IsAllRequirement = 0
					BEGIN
						INSERT INTO #BasicSearchRequirement(RequirementID,Cnt)              
						SELECT DISTINCT RM.RequirementID ,2             
						FROM RequirementMaster RM WITH (NOLOCK)              
						INNER JOIN RequirementAssignTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID              
							AND RUT.IsRequirementAssignedActive = 1              
						INNER JOIN (              
									SELECT ROW_NUMBER() OVER(PARTITION BY PipeLinedRequirementID ORDER BY RequirementPipelineTxnID DESC) RN,              
										   PipeLinedRequirementID,              
										   IsActive              
									FROM RequirementPipelineTxn WITH (NOLOCK)              
								) X ON X.RN = 1              
							AND X.PipeLinedRequirementID = RM.RequirementID              
						INNER JOIN #BasicSearchRequirement TM WITH (NOLOCK) ON tm.RequirementID = RM.RequirementID              
						WHERE RUT.UserID = @UserID              
							AND ((@PipelineStatusID IS NULL) OR 
								(@PipelineStatusID = 1 AND X.IsActive = 1) OR 
								(@PipelineStatusID = 0 AND X.IsActive = 0)) 
							AND RM.RequirementID IN (              
								SELECT RequirementID 
								FROM RequirementAssignTxn a 
								WHERE a.RequirementID = RM.RequirementID 
									AND a.UserID = @UserID 
									AND a.IsRequirementAssignedActive = 1
								UNION 
								SELECT RequirementID 
								FROM RequirementUserTxn a 
								WHERE a.RequirementID = RM.RequirementID 
									AND (a.TeamLead = @UserID OR a.AccountManager = @UserID)
							);           
					END
				ELSE IF (@RoleID IN (10, 14, 8))  -- Search Associate, Team Lead, Recruiter
					BEGIN
						INSERT INTO #BasicSearchRequirement(RequirementID,Cnt)              
						SELECT DISTINCT RM.RequirementID ,2             
						FROM RequirementMaster RM WITH (NOLOCK)              
						INNER JOIN #BasicSearchRequirement TM WITH (NOLOCK) ON tm.RequirementID = RM.RequirementID             
						INNER JOIN (              
							SELECT 
								ROW_NUMBER() OVER (PARTITION BY PipeLinedRequirementID ORDER BY RequirementPipelineTxnID DESC) AS RN,
								PipeLinedRequirementID,
								IsActive
							FROM RequirementPipelineTxn WITH (NOLOCK)
							) X ON X.RN = 1 
								AND X.PipeLinedRequirementID = RM.RequirementID              
						LEFT JOIN RequirementAssignTxn RUT WITH (NOLOCK) 
							ON RUT.RequirementID = RM.RequirementID 
								AND RUT.IsRequirementAssignedActive = 1
						WHERE(
							(@PipelineStatusID IS NULL) OR 
							(@PipelineStatusID = 1 AND X.IsActive = 1) OR 
							(@PipelineStatusID = 0 AND X.IsActive = 0))              
							AND RUT.UserID = @UserID 
							AND RM.RequirementID IN (
								SELECT RequirementID 
								FROM RequirementAssignTxn a 
								WHERE a.RequirementID = RM.RequirementID 
								AND a.UserID = @UserID 
								AND a.IsRequirementAssignedActive = 1
								UNION 
								SELECT RequirementID 
								FROM RequirementUserTxn a 
								WHERE a.RequirementID = RM.RequirementID 
								AND (a.TeamLead = @UserID OR a.AccountManager = @UserID)
							)
					END;
				ELSE
					BEGIN
						INSERT INTO  #BasicSearchRequirement(RequirementID,Cnt)            
						SELECT DISTINCT RM.RequirementID,2              
						FROM RequirementMaster RM WITH (NOLOCK)              
						INNER JOIN (
							SELECT 
								ROW_NUMBER() OVER (PARTITION BY PipeLinedRequirementID ORDER BY RequirementPipelineTxnID DESC) AS RN,
								PipeLinedRequirementID,
								IsActive
							FROM RequirementPipelineTxn WITH (NOLOCK)
							) X ON X.RN = 1 
								AND X.PipeLinedRequirementID = RM.RequirementID              
						LEFT JOIN RequirementAssignTxn RUT WITH (NOLOCK) 
							ON RUT.RequirementID = RM.RequirementID 
								AND RUT.IsRequirementAssignedActive = 1              
						INNER JOIN #BasicSearchRequirement TM WITH (NOLOCK) ON tm.RequirementID = RM.RequirementID         
						WHERE (
							(@PipelineStatusID IS NOT NULL AND @PipelineStatusID = 1 AND X.IsActive = 1) OR 
							(@PipelineStatusID IS NOT NULL AND @PipelineStatusID = 0 AND X.IsActive = 0) OR 
							(@PipelineStatusID IS NULL))              
						AND ((RUT.UserID = @UserID AND RM.RequirementID IN (
								SELECT RequirementID 
								FROM RequirementAssignTxn a 
								WHERE a.RequirementID = RM.RequirementID 
								AND a.UserID = @UserID 
								AND a.IsRequirementAssignedActive = 1
								)) 
								OR RM.RequirementID IN (
								SELECT RequirementID 
								FROM RequirementUserTxn a 
								WHERE a.RequirementID = RM.RequirementID 
								AND (a.TeamLead = @UserID OR a.AccountManager = @UserID))
							);
					END
			END
		ELSE
			BEGIN
				IF(@IsAllRequirement=0)
					BEGIN
						INSERT INTO #BasicSearchRequirement(RequirementID,Cnt)              
						SELECT DISTINCT RM.RequirementID ,2            
						FROM RequirementMaster RM WITH (NOLOCK)              
						INNER JOIN RequirementAssignTxn RUT WITH (NOLOCK) 
							ON RUT.RequirementID = RM.RequirementID 
								AND RUT.IsRequirementAssignedActive = 1              
						INNER JOIN #BasicSearchRequirement TM WITH (NOLOCK) ON tm.RequirementID = RM.RequirementID              
						WHERE RUT.UserID = @UserID              
							AND NOT EXISTS (              
								SELECT 1              
								FROM RequirementPipelineTxn WITH (NOLOCK)              
								WHERE PipeLinedRequirementID = RM.RequirementID              
							)              
							AND RM.RequirementID IN (
									SELECT RequirementID 
									FROM RequirementUserTxn a 
									WHERE a.RequirementID = RM.RequirementID 
									AND (a.TeamLead = @UserID OR a.AccountManager = @UserID)
								)
					END
				ELSE IF (@RoleID IN (10, 14, 8)) -- Search Associate, Team Lead, Recruiter
					BEGIN
						INSERT INTO #BasicSearchRequirement(RequirementID,Cnt)
						SELECT DISTINCT RM.RequirementID,2
						FROM RequirementMaster RM WITH (NOLOCK)
						INNER JOIN #BasicSearchRequirement TM WITH (NOLOCK) ON tm.RequirementID = RM.RequirementID         
						WHERE NOT EXISTS (
							SELECT 1
							FROM RequirementPipelineTxn WITH (NOLOCK)
							WHERE PipeLinedRequirementID = RM.RequirementID
							)
							AND (RM.RequirementID IN (
									SELECT RequirementID 
									FROM RequirementAssignTxn a WITH (NOLOCK) 
									WHERE a.RequirementID = RM.RequirementID 
									AND a.UserID = @UserID 
									AND a.IsRequirementAssignedActive = 1
								)
								OR EXISTS (
									SELECT 1 
									FROM RequirementUserTxn a WITH (NOLOCK) 
									WHERE a.RequirementID = RM.RequirementID 
									AND @UserID IN (a.AccountManager, a.TeamLead))							
								)
						--AND RM.CreatedDate BETWEEN @StartDate AND @EndDate
				END;

		END
	
		IF @ClientIDs IS NOT NULL AND @ClientIDs <> ''
			BEGIN
				INSERT INTO #BasicSearchRequirement(RequirementID,Cnt)              
				SELECT DISTINCT RM.RequirementID,3              
				FROM RequirementMaster RM WITH (NOLOCK)              
				INNER JOIN DBO.Split(@ClientIDs, ',') AS clients              
					ON clients.data = RM.ClientID              
				WHERE EXISTS              
				(              
					SELECT 1              
					FROM #BasicSearchRequirement              
					WHERE RequirementID = RM.RequirementID              
				);              
			END;              

		IF(@SearchString IS NOT NULL AND @SearchString <> '' AND @SearchString <> '""')
			BEGIN
				DECLARE  @Req_SearchQueryLogId TABLE (Req_SearchQueryLogId INT)    
    
				INSERT INTO @Req_SearchQueryLogId(Req_SearchQueryLogId)     
				EXEC [dbo].[usp_IU_SearchQueryLog]     
					@SearchQueryLogId  = 0,    
					@StoredProcName  = 'Beta_usp_GetAll_Requirement_Filter',    
					@SearchString = @SearchString,    
					@UserID = @UserID    
				Select  @SearchString = dbo.udf_ProperStringforFullTextSearch(@SearchString) 

				INSERT INTO #BasicSearchRequirement(RequirementID,Cnt) 
				SELECT RequirementID,4
				FROM (
					 ----Search in RequirementSearchString
					SELECT DISTINCT RM.RequirementID
					FROM RequirementSearchString RM WITH (NOLOCK)
					INNER JOIN CONTAINSTABLE(RequirementSearchString, SearchString, @SearchString) AS ft
						ON RM.RequirementID = ft.[KEY]
					WHERE EXISTS (
						SELECT 1
						FROM #BasicSearchRequirement
						WHERE RequirementID = RM.RequirementID
					)
					UNION ALL

					---- Search in RequirementMaster with location check
					SELECT DISTINCT RM.RequirementID
					FROM RequirementMaster RM WITH (NOLOCK)
					INNER JOIN CONTAINSTABLE(RequirementMaster, (RequirementCode, RequirementJobDescription, ClientJobCode, ActualRequirement), @SearchString) AS ft
					ON RM.RequirementID = ft.[KEY]
					WHERE EXISTS (
						SELECT 1
						FROM #BasicSearchRequirement
						WHERE RequirementID = RM.RequirementID
					)

					UNION ALL

					 ----Search in ZIPCodeMaster
					SELECT DISTINCT RL.RequirementID
					FROM  RequirementLocation RL WITH (NOLOCK)
					INNER JOIN AddressMaster AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
					INNER JOIN ZIPCodeMaster ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
					INNER JOIN CONTAINSTABLE(ZIPCodeMaster, ZipCode, @SearchString) AS ftZip ON ZCM.ZIPCodeID = ftZip.[KEY]
					WHERE EXISTS (
						SELECT 1
						FROM #BasicSearchRequirement
						WHERE RequirementID = RL.RequirementID
					)
					UNION ALL

					 ----Search in CityMaster
					SELECT DISTINCT RL.RequirementID
					FROM RequirementLocation RL WITH (NOLOCK) 
					INNER JOIN AddressMaster AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
					INNER JOIN ZIPCodeMaster ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
					INNER JOIN CityMaster CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID
					INNER JOIN CONTAINSTABLE(CityMaster, CityName, @SearchString) AS ftCity ON CM.CityID = ftCity.[KEY]
					WHERE EXISTS (
						SELECT 1
						FROM #BasicSearchRequirement
						WHERE RequirementID = RL.RequirementID
					)
					UNION ALL

					 ----Search in JobTitleMaster
					SELECT DISTINCT RM.RequirementID
					FROM RequirementMaster RM WITH (NOLOCK)
					INNER JOIN JobTitleMaster JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID
					INNER JOIN CONTAINSTABLE(JobTitleMaster, JobTitleText, @SearchString) AS ftJob ON JT.JobTitleID = ftJob.[KEY]
					WHERE EXISTS (
						SELECT 1
						FROM #BasicSearchRequirement
						WHERE RequirementID = RM.RequirementID
					)
					UNION ALL

					-- Search in ClientMaster
					SELECT DISTINCT RM.RequirementID
					FROM RequirementMaster RM WITH (NOLOCK)
					INNER JOIN ClientMaster CMst ON RM.ClientID = CMst.ClientID
					INNER JOIN CONTAINSTABLE(ClientMaster, ClientName, @SearchString) AS ftClient ON CMst.ClientID = ftClient.[KEY]
					WHERE EXISTS (
						SELECT 1
						FROM #BasicSearchRequirement
						WHERE RequirementID = RM.RequirementID
					)
				) AS Combine
				--SELECT DISTINCT RM.RequirementID,4
				--FROM RequirementSearchString RM WITH (NOLOCK)
				--WHERE CONTAINS(SearchString, @SearchString)
				--AND EXISTS (
				--	SELECT 1
				--	FROM #BasicSearchRequirement
				--	WHERE RequirementID = RM.RequirementID
				--)

				--UNION ALL

				--SELECT DISTINCT RM.RequirementID,4
				--FROM RequirementMaster RM WITH (NOLOCK)
				--WHERE RM.CompanyID = @CompanyID
				--	AND (
				--		CONTAINS((RequirementCode, RequirementJobDescription, ClientJobCode, ActualRequirement), @SearchString)
				--		OR EXISTS (
				--			SELECT 1
				--			FROM RequirementLocation RL WITH (NOLOCK)
				--			INNER JOIN AddressMaster AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
				--			INNER JOIN ZIPCodeMaster ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
				--			INNER JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID
				--			WHERE RM.RequirementID = RL.RequirementID
				--			  AND (CONTAINS(ZCM.ZipCode, @SearchString) OR CONTAINS(CM.CityName, @SearchString))
				--		)
				--	)
				--	AND EXISTS (
				--		SELECT 1
				--		FROM #BasicSearchRequirement
				--		WHERE RequirementID = RM.RequirementID
				--	)

				--UNION ALL

				--SELECT DISTINCT RM.RequirementID,4
				--FROM RequirementMaster RM WITH (NOLOCK)
				--INNER JOIN JobTitleMaster JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID
				--WHERE  CONTAINS(JobTitleText, @SearchString)
				--	AND EXISTS (
				--		SELECT 1
				--		FROM #BasicSearchRequirement
				--		WHERE RequirementID = RM.RequirementID
				--	)

				--UNION ALL

				--SELECT DISTINCT RM.RequirementID,4
				--FROM RequirementMaster RM WITH (NOLOCK)
				--INNER JOIN ClientMaster CMst ON RM.ClientID = CMst.ClientID
				--WHERE CONTAINS(ClientName, @SearchString)
				--	AND EXISTS (
				--		SELECT 1
				--		FROM #BasicSearchRequirement
				--		WHERE RequirementID = RM.RequirementID
				--	);
			END
		
		IF @StateID <> 0
			BEGIN              
				INSERT INTO #BasicSearchRequirement(RequirementID,Cnt)
				SELECT DISTINCT RM.RequirementID,5              
				FROM RequirementMaster RM WITH (NOLOCK)              
				LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID              
				LEFT OUTER JOIN AddressMaster AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID              
				LEFT OUTER JOIN ZIPCodeMaster ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID              
				LEFT OUTER JOIN CityMaster CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID              
				LEFT OUTER JOIN StateMaster SM WITH (NOLOCK) ON CM.StateID = SM.StateID              
				WHERE SM.StateID = @StateID              
					AND EXISTS(              
						SELECT 1              
						FROM #BasicSearchRequirement              
						WHERE RequirementID = RM.RequirementID              
					)              
				OR RM.RequirementID IN (              
					SELECT RM2.RequirementID              
					FROM RequirementOtherLocation RM2 WITH (NOLOCK)              
					LEFT OUTER JOIN AddressMaster AM2 WITH (NOLOCK) ON RM2.AddressID = AM2.AddressID              
					LEFT OUTER JOIN ZIPCodeMaster ZCM2 WITH (NOLOCK) ON AM2.ZIPCodeID = ZCM2.ZIPCodeID              
					LEFT OUTER JOIN CityMaster CM2 WITH (NOLOCK) ON ZCM2.CityID = CM2.CityID              
					LEFT OUTER JOIN StateMaster SM2 WITH (NOLOCK) ON CM2.StateID = SM2.StateID              
					WHERE SM2.StateID = @StateID              
				  AND EXISTS(              
						SELECT 1              
						FROM #BasicSearchRequirement              
						WHERE RequirementID = RM2.RequirementID              
					)              
				);              
			END
	
		IF @ZipCodeID <> 0
			BEGIN
				IF @Miles = 0 OR @Miles IS NULL
					BEGIN
						SET @Miles = 5;              
					END              

				DECLARE @OLat FLOAT, @OLong FLOAT;              
				DECLARE @GEO1 GEOGRAPHY = NULL;              

				-- Delete Temp if Exists              
				IF OBJECT_ID('tempdb..#tmpZip') IS NOT NULL
					BEGIN
						DROP TABLE #tmpZip;              
					END              

				SELECT @OLat = zm.Latitude, @OLong = zm.Longitude               
				FROM ZIPCodeMaster ZM WITH (NOLOCK)               
				WHERE zm.ZIPCodeID = @ZipCodeID;              

				--==================================================              
				IF @OLat IS NOT NULL AND @OLong IS NOT NULL
					BEGIN              
						SET @geo1 = GEOGRAPHY::Point(@OLat, @OLong, 4326);              
					END;           

				WITH TmpMiles AS
				(              
					SELECT RL.RequirementID,              
						   CASE WHEN @OLat IS NOT NULL THEN ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(ZCM.Latitude, 0), ISNULL(ZCM.Longitude, 0), 4326)))/1609.344, 2) ELSE 0 END AS Miles              
					FROM RequirementLocation RL WITH (NOLOCK)              
					INNER JOIN AddressMaster AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID              
					INNER JOIN ZIPCodeMaster ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID              
					WHERE EXISTS (SELECT 1 FROM #BasicSearchRequirement WHERE RequirementID = RL.RequirementID)              
          
					UNION ALL              
          
					SELECT RL.RequirementID,              
						   CASE WHEN @OLat IS NOT NULL THEN ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(ZCM.Latitude, 0), ISNULL(ZCM.Longitude, 0), 4326)))/1609.344, 2) ELSE 0 END AS Miles              
					FROM RequirementOtherLocation RL WITH (NOLOCK)              
					INNER JOIN AddressMaster AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID              
					INNER JOIN ZIPCodeMaster ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID              
					WHERE EXISTS (SELECT 1 FROM #BasicSearchRequirement WHERE RequirementID = RL.RequirementID)              
				)              

				INSERT INTO #BasicSearchRequirement(RequirementID,Cnt)               
				SELECT DISTINCT RM.RequirementID,5              
				FROM RequirementMaster RM WITH (NOLOCK)              
				INNER JOIN TmpMiles TM ON TM.RequirementID = RM.RequirementID              
				WHERE TM.Miles <= @Miles              
				  AND EXISTS              
				(              
					SELECT 1              
					FROM #BasicSearchRequirement              
					WHERE RequirementID = RM.RequirementID              
				);              

			END;              

		IF @RangamCategoryIDs IS NOT NULL AND @RangamCategoryIDs <> ''
			BEGIN
				INSERT INTO #BasicSearchRequirement(RequirementID,Cnt)              
				SELECT DISTINCT RM.RequirementID ,6             
				FROM RequirementMaster RM WITH (NOLOCK)              
				INNER JOIN DBO.Split(@RangamCategoryIDs, ',') AS rangamcategory              
					ON rangamcategory.data = RM.CategoryID              
				WHERE EXISTS              
				(              
					SELECT 1              
					FROM #BasicSearchRequirement              
					WHERE RequirementID = RM.RequirementID              
				);              
		END;
		
		IF @ClientCategory IS NOT NULL AND @ClientCategory <> ''
			BEGIN
				INSERT INTO #BasicSearchRequirement(RequirementID,Cnt)
				SELECT DISTINCT RCD.RequirementID  ,7            
				FROM RequirementCategoryDetail RCD WITH (NOLOCK)              
				INNER JOIN RequirementMaster RM WITH (NOLOCK)              
					ON RCD.RequirementID = RM.RequirementID              
				WHERE EXISTS (
					SELECT 1 
					FROM DBO.Split(@ClientCategory, ',') 
					WHERE PATINDEX('%' + data + '%', RCD.RequirementClientCategory) >= 1
				)              
				AND EXISTS              
				(              
					SELECT 1              
					FROM #BasicSearchRequirement              
					WHERE RequirementID = RM.RequirementID              
				);              
            END;

		IF @StatusIDs IS NOT NULL AND @StatusIDs <> ''
			BEGIN
				INSERT INTO #BasicSearchRequirement(RequirementID,Cnt)  
				SELECT DISTINCT RM.RequirementID,8
				FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
				INNER JOIN DBO.Split(@StatusIDs, ',') statusid ON statusid.data = RST.StatusID
				WHERE  EXISTS
				(
					SELECT 1
					FROM #BasicSearchRequirement
					WHERE RequirementID = RM.RequirementID
				);
				SET @SCNT = @SCNT + 1;
			END;
		
		IF @AccountManagerID IS NOT NULL AND @AccountManagerID <> 0
			BEGIN
				PRINT 'AccountManagerID';              
				INSERT INTO #BasicSearchRequirement(RequirementID,Cnt)
				SELECT DISTINCT RM.RequirementID,9
				FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
				WHERE RUT.AccountManager = @AccountManagerID
				AND EXISTS
				(
					SELECT 1
					FROM #BasicSearchRequirement
					WHERE RequirementID = RM.RequirementID
				);
			END;
		
		IF @VMSManagerID IS NOT NULL AND @VMSManagerID <> 0
			BEGIN
				INSERT INTO #BasicSearchRequirement(RequirementID,Cnt)
				SELECT DISTINCT RM.RequirementID,10
				FROM RequirementVMSManager RM WITH (NOLOCK)
				INNER JOIN ClientContactTxn RUT WITH (NOLOCK) ON RUT.ClientContactTxnID = RM.ClientContactTxnID
				WHERE RUT.ClientContactTxnID = @VMSManagerID
				AND EXISTS
				(
					SELECT 1
					FROM #BasicSearchRequirement
					WHERE RequirementID = RM.RequirementID
				);

				-- Check for requirements assigned to the Team Lead
				INSERT INTO #BasicSearchRequirement(RequirementID,Cnt)
				SELECT DISTINCT a.RequirementID,10
				FROM RequirementAssignTxn a WITH (NOLOCK)
				WHERE a.UserID = @TeamLeadID
				AND  EXISTS
				(
					SELECT 1
					FROM #BasicSearchRequirement
					WHERE RequirementID = a.RequirementID
				);

			END;
			
		IF @TeamLeadID IS NOT NULL AND @TeamLeadID <> 0
			BEGIN
				-- PRINT 'TeamLeadID';              
				INSERT INTO #BasicSearchRequirement(RequirementID,Cnt)
				SELECT DISTINCT RM.RequirementID,11
				FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
				WHERE RUT.TeamLead = @TeamLeadID
				AND EXISTS
				(
					SELECT 1
					FROM #BasicSearchRequirement
					WHERE RequirementID = RM.RequirementID
				);

				--INSERT INTO #BasicSearchRequirement(RequirementID,Cnt)
				--SELECT DISTINCT RM.RequirementID,11
				--FROM RequirementMaster RM WITH (NOLOCK)
				--INNER JOIN RequirementAssignTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
				--WHERE RUT.UserID = @TeamLeadID
				--AND RUT.IsRequirementAssignedActive = 1
				--AND EXISTS
				--(
				--	SELECT 1
				--	FROM #BasicSearchRequirement
				--	WHERE RequirementID = RM.RequirementID
				--);

			END
			
			------ Recruiter of Requirement Search ----------- 
		IF @RecruiterID IS NOT NULL AND @RecruiterID <> 0
			BEGIN
				-- PRINT 'RecruiterID';              
				INSERT INTO #BasicSearchRequirement(RequirementID,Cnt)
				SELECT DISTINCT RM.RequirementID,12
				FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN RequirementAssignTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
				WHERE  RUT.UserID = @RecruiterID
				AND RUT.IsRequirementAssignedActive = 1
				AND EXISTS
				(
					SELECT 1
					FROM #BasicSearchRequirement
					WHERE RequirementID = RM.RequirementID
				);

				SET @SCNT = @SCNT + 1;
			END;

			------ Service Delivery Manager of Requirement Search --------- 
		IF @SDMID IS NOT NULL AND @SDMID <> 0
			BEGIN
				-- PRINT 'Service Delivery Manager ID';              
				INSERT INTO #BasicSearchRequirement(RequirementID,Cnt)
				SELECT DISTINCT RM.RequirementID,13
				FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
				WHERE RUT.SDMID = @SDMID
				AND EXISTS
				(
					SELECT 1
					FROM #BasicSearchRequirement
					WHERE RequirementID = RM.RequirementID
				);
		END;

		   


		IF @IsVetsRequirement = 1
			BEGIN
				INSERT INTO #BasicSearchRequirement(RequirementID,Cnt)
				SELECT DISTINCT RM.RequirementID,14
				FROM RequirementMaster RM WITH (NOLOCK)
				WHERE RM.CompanyID = @CompanyID
				AND RM.IsVetsRequirement = @IsVetsRequirement
				AND EXISTS
				(
					SELECT 1
					FROM #BasicSearchRequirement
					WHERE RequirementID = RM.RequirementID
				);
				SET @SCNT = @SCNT + 1;
			END;

		IF @IsJobPostOnZipRecruiter > 0
			BEGIN
				INSERT INTO #BasicSearchRequirement(RequirementID,Cnt)
				SELECT DISTINCT RM.RequirementID,15
				FROM RequirementMaster RM WITH (NOLOCK)
				WHERE RM.CompanyID = @CompanyID
				AND RM.IsJobPostInZipRecruiter = @IsJobPostOnZipRecruiter
				AND EXISTS
				(
					SELECT 1
					FROM #BasicSearchRequirement
					WHERE RequirementID = RM.RequirementID
				);
			END;

		IF @IsJobRemote > 0
			BEGIN
				-- PRINT '@IsJobRemote';              
				INSERT INTO #BasicSearchRequirement(RequirementID,Cnt)
				SELECT DISTINCT RM.RequirementID,16
				FROM RequirementMaster RM WITH (NOLOCK)
				WHERE RM.IsRemoteLocation = @IsJobRemote
				AND EXISTS
				(
					SELECT 1
					FROM #BasicSearchRequirement
					WHERE RequirementID = RM.RequirementID
				);

			END;
		
		IF @IsPriorityHigh > 0  -- when Leader Board is selected this will execute
			BEGIN
				-- PRINT '@IsJobRemote';              
				INSERT INTO #BasicSearchRequirement(RequirementID,Cnt)
				SELECT DISTINCT RM.RequirementID,17
				FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN RequirementPointsTxn RPT WITH (NOLOCK) ON RPT.RequirementID = RM.RequirementID
				WHERE RM.CompanyID = @CompanyID
				AND RPT.Points BETWEEN 76 AND 100  -- More readable condition
				AND EXISTS
				(
					SELECT 1
					FROM #BasicSearchRequirement
					WHERE RequirementID = RM.RequirementID
				);
			END;
		
		IF @ZeroSubmissionRequirement > 0
			BEGIN
				INSERT INTO #BasicSearchRequirement(RequirementID,Cnt)
				SELECT DISTINCT RM.RequirementID,18
				FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN vw_RequirementActionStatus VRAS WITH (NOLOCK)
					ON VRAS.RequirementID = RM.RequirementID
				WHERE RM.CompanyID = @CompanyID
				AND (Submission + Shortlisted + Interview + [Offer Received] + [Offer Accepted]) = 0
				AND EXISTS
				(
					SELECT 1
					FROM #BasicSearchRequirement
					WHERE RequirementID = RM.RequirementID
				);
			END;
			
		-- Director Service Delivery --- Sweta Rana -- 22-12-2020    
		IF @DSDID IS NOT NULL AND @DSDID <> 0    
			BEGIN
				INSERT INTO #BasicSearchRequirement(RequirementID,Cnt)
				SELECT DISTINCT RM.RequirementID,19
				FROM RequirementMaster RM WITH (NOLOCK)    
				INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID    
				WHERE  RUT.DSDID = @DSDID    
					AND EXISTS    
					(    
						SELECT 1    
						FROM #BasicSearchRequirement    
						WHERE RequirementID = RM.RequirementID    
					); 
			END; 
		
		INSERT INTO #BasicSearchRequirementID(RequirementID,Cnt)
		select requirementID,count(0) FROM #BasicSearchRequirement
		group by requirementID 
		order by count(0) desc

		DECLARE @Maxd int
		SELECT @maxd=MAX(CNT) FROM #BasicSearchRequirementID
		
		DELETE FROM #BasicSearchRequirementID where cnt<@Maxd
		
		SELECT TotalCount = COUNT(RM.RequirementID) OVER(),   
			RM.RequirementID,
			RequirementCode = CASE 
				WHEN (CLM.ClientName LIKE '%ITCS%' AND (RM.ClientJobCode IS NOT NULL OR RM.ClientJobCode <> '')) 
				THEN RM.RequirementCode + ' - ' + RM.ClientJobCode 
				ELSE RM.RequirementCode 
			END, 
			--TeamLeadName = TLUM.DisplayUserName, 
			--AccountManagerName = AMUM.DisplayUserName, 
			AM.BaseAddress AS MainAddress, 
			AM.CityName, 
			AM.StateName, 
			AM.ZIPCode, 
			JT.JobTitleText, 
			CLM.ClientName, 
			RD.CreatedDate, 
			RD.ModifiedDate, 
			SearchString = STUFF(
				(
					SELECT ', ' + SearchString 
					FROM RequirementSearchString RSS WITH (NOLOCK) 
					WHERE RequirementSearchStringID IN 
					(
						SELECT MIN(RequirementSearchStringID) 
						FROM RequirementSearchString RSSS WITH (NOLOCK) 
						WHERE RSSS.RequirementID = RM.RequirementID 
						GROUP BY SearchString
					) 
					FOR XML PATH('')
				), 1, 1, ''
			),
			RUC.RequirementUpdateClientText, 
			RR.BillRateFromClient, 
			RR.PayRateToCandidate, 
			RequirementCloseTentativeDate = CONCAT(
				CONVERT(varchar(10), ISNULL(DueDate, RequirementCloseTentativeDate), 101), 
				' ', FORMAT(ISNULL(DueDate, RequirementCloseTentativeDate), 'hh:mm tt')
			), 
			Owners = STUFF(
				(
					SELECT ', ' + UM.DisplayUserName 
					FROM RequirementAssignTxn RAS WITH (NOLOCK) 
					INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RAS.USERID 
					WHERE RAS.IsRequirementAssignedActive = 1 AND RAS.RequirementID = RM.RequirementID 
					FOR XML PATH('')
				), 1, 1, ''
			),
			TotalRejected = vRJT.TotalRejected, 
			TotalSubmission = ISNULL(TSubmission.TotalSubmission, 0), 
			ReadyToSubmit = ISNULL(RTS.ReadyToSubmit, 0), 
			ActiveSubmission = ISNULL(ASb.ActiveSubmission, 0), 
			RequiredSubmission = ISNULL(
				CASE 
					WHEN PositionsOpened = 0 OR PositionsOpened IS NULL THEN 
						CASE 
							WHEN Slots = 0 OR Slots IS NULL THEN 1 - ISNULL(ASb.ActiveSubmission, 0) 
							ELSE Slots - ISNULL(ASb.ActiveSubmission, 0) 
						END 
					ELSE 
						CASE 
							WHEN Slots = 0 OR Slots IS NULL THEN PositionsOpened - ISNULL(ASb.ActiveSubmission, 0) 
							ELSE (PositionsOpened * Slots) - ISNULL(ASb.ActiveSubmission, 0) 
						END 
				END, 0
			), 
			MailIn = 
				(
					(SELECT COUNT(RequirementID) 
					 FROM EmailReceiveFromSvcMaster rvc WITH (NOLOCK) 
					 INNER JOIN EmailReceiveFromSvcRequirement EReq WITH (NOLOCK) ON EReq.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID 
					 WHERE RequirementID IS NOT NULL AND RequirementID = RM.RequirementID AND EmailFolderID NOT IN (52, 21)
					) 
					+ 
					(SELECT COUNT(RequirementID) 
					 FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster rvc WITH (NOLOCK) 
					 INNER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcRequirement EReq WITH (NOLOCK) ON EReq.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID 
					 WHERE RequirementID IS NOT NULL AND RequirementID = RM.RequirementID AND EmailFolderID NOT IN (52, 21)
					)
				), 
			MailOut = 
				(
					(SELECT COUNT(1) 
					 FROM EmailToCandidate etc WITH (NOLOCK) 
					 LEFT JOIN EmailToCandidateTxn ETXN1 WITH (NOLOCK) ON ETXN1.EmailToCandidateID = etc.EmailToCandidateID 
					 LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = etc.UserID 
					 WHERE etc.RequirementID = RM.RequirementID AND etc.CompanyID = @CompanyID
					) 
					+ 
					(SELECT COUNT(1) 
					 FROM ArchiveDBData.Sourcepros.EmailToCandidate etc WITH (NOLOCK) 
					 LEFT JOIN ArchiveDBData.Sourcepros.EmailToCandidateTxn ETXN1 WITH (NOLOCK) ON ETXN1.EmailToCandidateID = etc.EmailToCandidateID 
					 LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = etc.UserID 
					 WHERE etc.RequirementID = RM.RequirementID AND etc.CompanyID = @CompanyID
					)
				), 
			ReqPriorSort.IsPriority, 
			Approved = CONVERT(BIT, 
				(CASE 
					WHEN RUT.IsTLApproved = 1 THEN 1 
					ELSE 0 
				END)
			), 
			ST.StatusName, 
			RM.DueDate, 
			IsPipelineReq = CASE 
				WHEN EXISTS 
				(
					SELECT 1 
					FROM RequirementPipelineTxn WITH (NOLOCK) 
					WHERE PipeLinedRequirementID = RM.RequirementID 
				) THEN 1 
				ELSE 0 
			END, 
			CallConfirmedOnPriority = 
				(
					SELECT COUNT(0) 
					FROM Selection S WITH (NOLOCK) 
					LEFT JOIN 
					(
						SELECT CandidateID, RequirementID, COUNT(0) AS cnt 
						FROM CandidateCallConversationTxn cct WITH (NOLOCK) 
						GROUP BY CandidateID, RequirementID 
					) CCall ON CCall.CandidateID = S.CandidateID AND CCall.RequirementID = S.RequirementID 
					WHERE S.PriorityID = 1 AND S.RequirementID = RM.RequirementID AND CCall.cnt IS NULL
				), 
			rm.IsVetsRequirement, 
			
			CallConfirmedOnPriorityCount = SUM(CASE 
				WHEN 
				(
					SELECT COUNT(0) 
					FROM Selection S WITH (NOLOCK) 
					LEFT JOIN 
					(
						SELECT CandidateID, RequirementID, COUNT(0) AS cnt 
						FROM CandidateCallConversationTxn cct WITH (NOLOCK) 
						GROUP BY CandidateID, RequirementID 
					) CCall ON CCall.CandidateID = S.CandidateID AND CCall.RequirementID = S.RequirementID 
					WHERE S.PriorityID = 1 AND S.RequirementID = RM.RequirementID AND CCall.cnt IS NULL
				) >= 1 THEN 1 
				ELSE 0 
			END) OVER(), 
			Requirement24hrswith0Submissions = SUM(CASE 
				WHEN DATEDIFF(hh, RD.CreatedDate, GETDATE()) >= 24 AND ISNULL(TSubmission.TotalSubmission, 0) = 0 THEN 1 
				ELSE 0 
			END) OVER(), 
			Requirement24hrswithHighPriority = SUM(CASE 
				WHEN DATEDIFF(hh, RD.CreatedDate, GETDATE()) <= 24 THEN 1 
				ELSE 0 
			END) OVER(), 
			ApprovedCount = SUM(CASE 
				WHEN RUT.IsTLApproved = 1 AND Rut.IsRCApproved = 1 THEN 0 
				ELSE 1 
			END) OVER(), 
			IsPriorityCount = SUM(CASE 
				WHEN ReqPriorSort.IsPriority = 1 THEN 1 
				ELSE 0 
			END) OVER(), 
			RPT.Points, 
			ModifiedBy = UM.DisplayUserName, 
			TotalSMS = 
			(
				SELECT COUNT(0) 
				FROM SMSMaster SMS WITH (NOLOCK) 
				WHERE SMS.RequirementID = RM.RequirementID 
			), 
			TotalCall = 
			(
				SELECT COUNT(0) 
				FROM CandidateCallConversationTxn cct WITH (NOLOCK) 
				WHERE cct.RequirementID = RM.RequirementID 
			), 
			
			RequirementSkills = '', 
			PriorityComment = STUFF(
				(
					SELECT '+, ' + RPS.Comments + '--' + CONVERT(NVARCHAR, RPS.PriorityDateFrom, 101) + '--' + ISNULL(UMM.DisplayUserName, '') 
					FROM RequirementPriorityStartDate RPS WITH (NOLOCK) 
					LEFT JOIN UserMaster UMM WITH (NOLOCK) ON RPS.CreatedBy = UMM.UserID 
					WHERE RPS.RequirementID = RM.RequirementID 
					ORDER BY RPS.PriorityID DESC 
					FOR XML PATH('')
				), 1, 2, ''
			),
			J.JobTypeID, 
			RI.AAI, 
			RI.TAI, 
			RM.RequirementDuration, 
			rm.RequirementOpenDate, 
			club.ClubName, 
			PCM.PriorityCategoryName, 
			CASE 
				WHEN CAST(RM.CREATEDDATE AS DATE) BETWEEN @StartDate AND @EndDate THEN 'New Reqs' 
				ELSE 'Old Reqs' 
			END AS ReqPriority, 
			CreatedTime = CONVERT(varchar, RM.CreatedDate, 108), 
			CCM.CategoryName, 
			RM.ClientID, 
			ISNULL(Cur.CurrencySymbol, '$') AS CurrencySymbol, 
			ISNULL(RR.MinPayRate, 0) AS MinPayRate, 
			ISNULL(RR.PayRateToCandidate, 0) AS MaxPayRate, 
			RangamSiteRequirementURL = CAST(@RangamCareerURL + CAST(RM.RequirementID AS varchar) AS Varchar(MAX)), 
			CM.CountryName 
		FROM 
			#BasicSearchRequirementID bsm 
			INNER JOIN RequirementMASter RM WITH (NOLOCK) ON bsm.RequirementID = RM.RequirementID 
			LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID 
			LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID 
			--LEFT OUTER JOIN UserMaster TLUM WITH (NOLOCK) ON RUT.TeamLead = TLUM.UserID 
			--LEFT OUTER JOIN UserMaster AMUM WITH (NOLOCK) ON RUT.AccountManager = AMUM.UserID 
			LEFT OUTER JOIN Beta_vw_AddressDetail AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID 
			LEFT OUTER JOIN ClientMaster CLM WITH (NOLOCK) ON RM.ClientID = CLM.ClientID 
			LEFT OUTER JOIN ClientAccountType CATM WITH (NOLOCK) ON CATM.ClientAccountTypeID = CLM.ClientAccountTypeID 
			LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID 
			LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID 
			LEFT OUTER JOIN RequirementUpdateClient RUC WITH (NOLOCK) ON RUC.RequirementID = RM.RequirementID 
			LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID 
			LEFT OUTER JOIN PayRateTypeMaster PRT WITH (NOLOCK) ON PRT.PayRateTypeID = RR.PayRateTypeID 
			LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID 
			LEFT OUTER JOIN StatusMaster ST WITH (NOLOCK) ON RST.StatusID = ST.StatusID 
			LEFT OUTER JOIN Beta_vw_TotalSubmission TSubmission WITH (NOLOCK) ON TSubmission.RequirementID = RM.RequirementID 
			LEFT OUTER JOIN Beta_vw_ReadyToSubmit RTS WITH (NOLOCK) ON RTS.RequirementID = RM.RequirementID 
			LEFT OUTER JOIN Beta_vw_ActiveSubmission ASb WITH (NOLOCK) ON ASb.RequirementID = RM.RequirementID 
			LEFT OUTER JOIN Beta_vw_TotalRejected vRJT WITH (NOLOCK) ON vRJT.RequirementID = RM.RequirementID 
			LEFT JOIN RequirementPointsTxn RPT WITH (NOLOCK) ON RPT.RequirementID = RM.RequirementID 
			LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RM.ModifiedBy 
			LEFT JOIN RequirementIndicator RI WITH (NOLOCK) ON RI.RequirementID = RM.RequirementID 
			LEFT OUTER JOIN CategoryMaster CCM WITH (NOLOCK) ON CCM.CategoryID = RM.CategoryID 
			LEFT OUTER JOIN ClubMaster club WITH (NOLOCK) ON club.ClubID = CCM.ClubID 
			LEFT OUTER JOIN PriorityCategoryMaster PCM WITH (NOLOCK) ON PCM.PriorityCategoryID = CLM.PriorityCategoryID 
			LEFT OUTER JOIN 
			(
				SELECT 
					RequirementID, 
					MAX(PriorityDateFrom) AS PriorityDateFrom, 
					IsPriority 
				FROM 
					RequirementPriorityStartDate WITH (NOLOCK) 
				WHERE 
					IsPriority = 1 
				GROUP BY 
					RequirementID, IsPriority 
			) ReqPriorSort ON ReqPriorSort.RequirementID = RM.RequirementID 
			LEFT OUTER JOIN JobTypeMaster J WITH (NOLOCK) ON RM.JobTypeID = J.JobTypeID 
			LEFT OUTER JOIN CurrencyMaster Cur WITH (NOLOCK) ON RM.CountryID = Cur.CountryID 
			LEFT OUTER JOIN CountryMaster CM WITH (NOLOCK) ON RM.CountryID = CM.CountryID 
		--WHERE 
		--	RM.IsRAR = -1 
		ORDER BY 
    CASE 
        WHEN @OrderBy = 'RequirementID' THEN RM.RequirementID 
        WHEN @OrderBy = 'JobTitleText' THEN JT.JobTitleText 
        WHEN @OrderBy = 'ClientName' THEN CLM.ClientName 
        WHEN @OrderBy = 'DueDate' THEN CAST(ISNULL(RM.DueDate, RM.RequirementCloseTentativeDate) AS DATE) 
        WHEN @OrderBy = 'ClientJobCode' THEN RM.ClientJobCode 
        WHEN @OrderBy = 'PriorityDateFrom' THEN ReqPriorSort.PriorityDateFrom 
        WHEN @OrderBy = 'CreatedDate' THEN RM.CreatedDate 
    END 
    -- Then specify the direction for the chosen field
    , CASE 
        WHEN @SortBy = 'DESC' THEN 1 
        ELSE 0 -- Sort descending by default
    END
		OFFSET @FirstRec ROWS 
		FETCH NEXT @PageSize ROWS ONLY 
		OPTION (MAXRECURSION 0, RECOMPILE);


		 DROP TABLE #BasicSearchRequirement;              
         DROP TABLE #BasicSearchRequirementID;    
             SET NOCOUNT OFF;    
         END TRY    
         BEGIN CATCH    
             EXEC uspErrorHandling;    
    -- UPDATE SearchQueryLog WITH(UPDLOCK)     
    --SET ComplationDate = Getdate()     
    --Where SearchQueryLog.SearchQueryLogId in (Select Req_SearchQueryLogId FROM @Req_SearchQueryLogId);    
         END CATCH;    
     END;

GO

