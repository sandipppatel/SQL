CREATE PROCEDURE [Usp_Requirement_Search_SA]    
/*=============================================    
 Author  : Sandip Patel    
 Create date : 04-11-2015    
 Description : Search Requirements    
 Parameters : Default parameters are Only Open Requirement means  status = 1 and Order by Job Title with Asc Order.    
    
----------------------------------------------------------------------------------------------------    
Update History :-    
----------------------------------------------------------------------------------------------------    
SrNo.                        UpdatedDate                    UpdatedBy                     Description    
----------------------------------------------------------------------------------------------------    
  
Select * from StateMaster Where StateShortName  = 'MA'
    
EXEC [dbo].[Usp_Requirement_Search_SA]    
  @PageNo = 1,    
  @PageSize = 20,    
  @IsAllRequirement = 1,    
  @AccountTypeID = 1,    
  @clientID = 227,    
  @StatusID = 1,    
  @OrderBy = N'PriorityDateFrom',    
  @SortBy = N'DESC',
  @CompanyID = 1,
  @CountryID = 1,
  @StateID   = 24    
    

	EXEC [dbo].[Usp_Requirement_Search_SA]      
@PageNo                   = 1,      
@PageSize                 = 100,      
@IsAllRequirement         = false,      
@UserID                   = 12362, 
@RoleID                   = 0,  
@AccountTypeID            = 1,      
@SearchString             = NULL,      
@ClientID                 = 227,      
@StatusID                 = 0,      
@StartDate                = NULL,      
@EndDate                  = NULL,      
@AccountManagerID         = 0,      
@VMSManagerID             = 0,      
@ResourceCoordinatorID    = 0,
@RecruiterID              = 0,   
@OnlyPipelineRequirement  = false, 
@PipelineStatusID         = false, 
@OrderBy                  = NULL,      
@SortBy                   = NULL, 
@CountryID      		  = 1,         
@StateID                  = 0, 
@RemoteOptionTypeID    	  = 0,       
@IsRAR                    = false,      
@IsVetsRequirement        = false,      
@CompanyID                = 14,
@flagActiveStage          = 0,      
@DepartmentID             = 0,      
@CostCenterNumber         = NULL,      
@RequirementID            = 0,      
@LocationID               = null,      
@ClientHiringManagerID    = 0,      
@JobTypeID                = null,
@ShowCrosspostJobs     	  = null,
@IsExport				  = 0 




     
EXEC [dbo].[Usp_Requirement_Search_SA]    
@PageNo                   = 1,    
@PageSize                 = 10,    
@IsAllRequirement         = 0,    
@UserID                   = 0,    
@AccountTypeID            = 1,    
@SearchString             = NULL,    
@ClientID                 = 227,    
@StatusID                 = 1,    
@StartDate                = NULL,    
@EndDate                  = NULL,    
@AccountManagerID         = 0,    
@VMSManagerID             = 0,    
@ResourceCoordinatorID    = 0,    
@RecruiterID              = 0,    
@RoleID                   = 0,    
@OrderBy                 = 'PriorityDateFrom',    
@SortBy                   = 'DESC',    
@OnlyPipelineRequirement  = 0,    
@PipelineStatusID         = null,    
@StateID                  = 0,    
@IsRAR                    = 0,    
@IsVetsRequirement        = 0,    
@CompanyID                = 1, --Added by Drashti on 29th May 2017    
@flagActiveStage          = 0,    
@RemoteOptionTypeID    = 0,    
@CountryID      = 1,    
@DepartmentID     = 0,    
@CostCenterNumber         = NULL,    
@RequirementID     = 0,    
@LocationID      = null,    
@ClientHiringManagerID    = 0,    
@JobTypeID                = null    
        
 =============================================    
 */    
    
---DECLARE    
@PageNo                  INT           = 1,    
@PageSize                INT           = 10,    
@IsAllRequirement        BIT           = 0,    
@UserID                  INT           = 0,    
@AccountTypeID           INT           = 1,    
@SearchString            VARCHAR(1500) = NULL,    
@ClientID                INT           = 227,    
@StatusID                VARCHAR(100)  = NULL, -- to allow multiple status search on 25 May 2021    
@StartDate               DATETIME      = NULL,    
@EndDate                 DATETIME      = NULL,    
@AccountManagerID        INT           = 0,    
@VMSManagerID            INT           = 0,    
@ResourceCoordinatorID   INT           = 0,    
@RecruiterID             INT           = 0,    
@RoleID                  INT           = 0,    
@OrderBy                 VARCHAR(50)   = 'RequirementID',    
@SortBy                  VARCHAR(5)    = 'ASC',    
@OnlyPipelineRequirement BIT           = 0,    
@PipelineStatusID        BIT           = 0,    
@StateID                 VARCHAR(500)  = '0',    
@IsRAR                   BIT           = 0,    
@IsVetsRequirement       BIT           = 0,    
@CompanyID               INT           = 1,      
@flagActiveStage         INT           = 0,    
@RemoteOptionTypeID		 INT     = 0,    
@CountryID               VARCHAR(500)  = '0',    
@DepartmentID			 INT     = 0,    
@CostCenterNumber        VARCHAR(100)  = NULL,    
@RequirementID			 INT     = 0,    
@LocationID				 VARCHAR(500)  = '1',    
@ClientHiringManagerID   INT     = 0,    
@JobTypeID               VARCHAR(100)  = NULL,     
@ShowCrosspostJobs		 INT =0,    
@IsExport				 BIT           = 0    
AS    
      BEGIN    
         BEGIN TRY    
            SET NOCOUNT ON;    
            
            DECLARE @FirstRec INT, @SCNT INT= 1 ;        
            DECLARE @PipelineID INT = 7    
    
             SELECT @FirstRec = (@PageNo - 1) * @PageSize;    
    
            IF OBJECT_ID('tempdb..#BasicSearchRequirement') IS NOT NULL        
            BEGIN        
            DROP TABLE #BasicSearchRequirement      
            END     
            
            IF OBJECT_ID('tempdb..#TempRequirementIDs') IS NOT NULL        
            BEGIN        
            DROP TABLE #TempRequirementIDs      
            END    
             CREATE TABLE #BasicSearchRequirement(ID INT,  RequirementID INT);    
             CREATE TABLE #TempRequirementIDs(RequirementID INT, TotalCount INT );    
     
    
             IF @CompanyID IS NULL    
                OR @CompanyID = 0    
                 BEGIN    
                     SET @CompanyID =    
                     (    
                         SELECT TOP 1 CompanyID    
                         FROM UserMaster WITH(NOLOCK)    
                         WHERE USERID = @UserID    
                     );    
                 END;    
         
     IF @LocationID = 'null'    
     OR @LocationID = '0'    
     OR @LocationID = ''    
     OR @LocationID = '1'    
                 BEGIN    
                     SET @LocationID = NULL;    
                 END;    
    
             DECLARE @tmpLocation TABLE(LocationID INT);    
             IF(@LocationID IS NOT NULL)    
                 BEGIN    
                     INSERT INTO @tmpLocation(LocationID)    
                            SELECT CAST(Data AS INT)    
                            FROM dbo.Split(@LocationID, ',');    
                 END;    
    
       
             IF @StartDate IS NULL    
                OR @StartDate = ''    
                 BEGIN    
                     SET @StartDate = DATEADD(YEAR, -10, GETDATE());    
                 END;    
             IF @EndDate IS NULL    
                OR @EndDate = ''    
                 BEGIN    
                     SET @EndDate = GETDATE();    
                 END;    


    ------ Requirement Wise Search -----------    
             IF @RequirementID IS NOT NULL    
                AND @RequirementID > 0    
                 BEGIN    
                     INSERT INTO #BasicSearchRequirement(ID,  RequirementID)   
                            SELECT  @SCNT,  RM.RequirementID    
                            FROM RequirementMaster RM WITH (NOLOCK)    
                            WHERE RM.RequirementID = @RequirementID
							AND ((@RemoteOptionTypeID > 0 and RM.RemoteOptionTypeID = @RemoteOptionTypeID)
									OR ((@RemoteOptionTypeID IS NULL or @RemoteOptionTypeID = 0) AND 1 = 1))    ;                                  
                 END; 
				ELSE
				 BEGIN
					INSERT INTO #BasicSearchRequirement(ID,  RequirementID)   
                            SELECT  @SCNT,  RM.RequirementID  
                        FROM RequirementMaster RM WITH (NOLOCK)    
						WHERE  rm.ClientID = @ClientID AND RM.CompanyID = @CompanyID
						AND ((@RemoteOptionTypeID > 0 and RM.RemoteOptionTypeID = @RemoteOptionTypeID)
						OR ((@RemoteOptionTypeID IS NULL or @RemoteOptionTypeID = 0) AND 1 = 1)) 
										;-- Universities and Support Providers should only show Open and Pipeline jobs    
				 END;
      
             ------------Basic Search     
             IF(@SearchString IS NOT NULL    
                AND @SearchString <> '')    
                 BEGIN    
                     PRINT 'Search string';    
                     SET @SCNT = @SCNT + 1 
                   
                     INSERT INTO #BasicSearchRequirement(ID,  RequirementID) ----  WITH(TABLOCKX)    
                            SELECT @SCNT as ID , RM.RequirementID    
                            FROM RequirementSearchString RM WITH (NOLOCK)    
                            WHERE CONTAINS(SearchString, @SearchString)    
                                  AND EXISTS    
										(    
											SELECT 1    
											FROM #BasicSearchRequirement    
											WHERE RequirementID = rm.RequirementID  
												AND ID = (@SCNT - 1) 
										)    
                            UNION    
                            SELECT @SCNT as ID  ,RM.RequirementID    
                            FROM RequirementMASter RM WITH (NOLOCK)    
                            WHERE CONTAINS((RequirementCode,    
                                            RequirementJobDescription,    
                                            ClientJobCode,    
                                            ActualRequirement), @SearchString)    
                                  AND EXISTS    
										(    
											SELECT 1    
											FROM #BasicSearchRequirement    
											WHERE RequirementID = rm.RequirementID    
												AND ID = (@SCNT - 1) 
										)    
                            UNION    
                            SELECT @SCNT as ID , RM.RequirementID    
                            FROM RequirementMASter RM WITH (NOLOCK)    
                                 INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID    
                                 INNER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID    
                                 INNER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID    
                            WHERE CONTAINS(ZipCode, @SearchString)    
                                  AND EXISTS    
									(    
										SELECT 1    
										FROM #BasicSearchRequirement    
										WHERE RequirementID = rm.RequirementID    
														AND ID = (@SCNT - 1) 
									)    
                            UNION    
							SELECT @SCNT as ID , RM.RequirementID    
                            FROM RequirementMASter RM WITH (NOLOCK)    
                                 INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID    
                                 INNER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID    
                                 INNER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID    
                                 INNER JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID    
                            WHERE CONTAINS(CityName, @SearchString)    
                                  AND EXISTS    
										(    
											SELECT 1    
											FROM #BasicSearchRequirement    
											WHERE RequirementID = rm.RequirementID    
												AND ID = (@SCNT - 1) 
										)    
                            UNION    
                            SELECT @SCNT as ID ,RM.RequirementID    
                            FROM RequirementMASter RM WITH (NOLOCK)    
                                 INNER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID    
                            WHERE CONTAINS(JobTitleText, @SearchString)    
                                  AND EXISTS    
									(    
										SELECT 1    
										FROM #BasicSearchRequirement    
										WHERE RequirementID = rm.RequirementID    
												AND ID = (@SCNT - 1) 
									)    
                            UNION    
                            SELECT @SCNT as ID , RM.RequirementID    
                            FROM RequirementMASter RM WITH (NOLOCK)    
                                 INNER JOIN ClientMaster CMst ON RM.ClientID = CMst.ClientID    
                            WHERE CONTAINS(ClientName, @SearchString)    
                                  AND EXISTS    
									(    
										SELECT 1    
										FROM #BasicSearchRequirement    
										WHERE RequirementID = rm.RequirementID    
														AND ID = (@SCNT - 1) 
									);    
                    
                 END;      




             ------------ Filter Requirement Criterias............... 
			  IF ISNULL(@CountryID,'0') <> '0' OR ISNULL(@StateID,'0') <> '0'    
			  BEGIN    
				PRINT  ' -------------@CountryID & @StateID  Filter Requirement Criterias ==---------------------------------'
    
			  IF(ISNULL(@CountryID,'0') <> '0')    
			   BEGIN    
					--DECLARE @tblCountryStates TABLE (CountryID INT, StateID INT);    
      
					--INSERT INTO @tblCountryStates     
					--SELECT distinct CountryID,StateID From 
					--	vw_AddressDetail WHERE CountryID IN (SELECT CAST(Data AS INT) FROM dbo.Split(@CountryID, ',')) AND     
					--StateID IN (SELECT CAST(Data AS INT) FROM dbo.Split(@StateID, ','))     
                     SET @SCNT = @SCNT + 1 
      
				INSERT INTO #BasicSearchRequirement (ID,  RequirementID)    
				SELECT DISTINCT @SCNT, RM.RequirementID    
				FROM RequirementMASter RM WITH (NOLOCK)    
				INNER JOIN #BasicSearchRequirement RT    
				 ON RM.RequirementID = RT.RequirementID     
				LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK)    
				 ON RM.RequirementID = RL.RequirementID    
				LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK)    
				 ON RL.AddressID = AM.AddressID    
				LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK)    
				 ON AM.ZIPCodeID = ZCM.ZIPCodeID    
				LEFT OUTER JOIN CityMaster CM WITH (NOLOCK)    
				 ON CM.CityID = ZCM.CityID    
				LEFT OUTER JOIN StateMaster SM WITH (NOLOCK)    
				 ON SM.StateID = CM.StateID    
				  WHERE EXISTS (SELECT 1 FROM dbo.Split(@CountryID, ',') where Data = Sm.CountryID)
				  AND RT.ID = (@SCNT - 1) 
				  --(SM.CountryID IN (SELECT CAST(Data AS INT) FROM dbo.Split(@CountryID, ',') where Data not in     
				  --(SELECT DISTINCT CountryID FROM @tblCountryStates)))     
				  --OR (SM.StateID IN (SELECT StateID FROM @tblCountryStates UNION SELECT CAST(Data AS INT) FROM dbo.Split(@StateID, ',')));    
    
			 
			   END    
			   --ELSE     
			   --BEGIN    
				  --INSERT INTO #BasicSearchRequirement    
				  --SELECT DISTINCT    
				  -- RM.RequirementID    
				  --FROM RequirementMASter RM WITH (NOLOCK)    
				  --INNER JOIN #BasicSearchRequirement RT    
				  -- ON RM.RequirementID = RT.RequirementID    
				  --LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK)    
				  -- ON RM.RequirementID = RL.RequirementID    
				  --LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK)    
				  -- ON RL.AddressID = AM.AddressID    
				  --LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK)    
				  -- ON AM.ZIPCodeID = ZCM.ZIPCodeID    
				  --LEFT OUTER JOIN CityMaster CM WITH (NOLOCK)    
				  -- ON CM.CityID = ZCM.CityID    
				  --LEFT OUTER JOIN StateMaster SM WITH (NOLOCK)    
				  -- ON SM.StateID = CM.StateID    
				  --WHERE (SM.StateID IN (SELECT DATA FROM dbo.Split(@StateID, ',')));    
				  --SET @SCNT = @SCNT + 1;    
			   --END    
			  END    
    
			---------Country Wide Search----------    
     
			------ Location Wise Search -----------    
             IF @LocationID IS NOT NULL    
                 BEGIN    
                     SET @SCNT = @SCNT + 1;    
                     INSERT INTO #BasicSearchRequirement  (ID,  RequirementID)    
                            SELECT DISTINCT @SCNT, RM.RequirementID    
                            FROM RequirementMaster RM WITH (NOLOCK)    
							LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID    
							INNER JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.StateID    
                                WHERE EXISTS    
										(    
											SELECT 1    
											FROM #BasicSearchRequirement  t   
											WHERE t.RequirementID = rm.RequirementID    
												AND t.ID = (@SCNT - 1) 
										)
                 END;    
           
            
             ------ Requirement Status Wise Search -----------    
             IF @StatusID = '0' OR @StatusID = ''    
				BEGIN    
					SET @StatusID = NULL;    
				END    
             IF @StatusID IS NOT NULL     
                 BEGIN    
                    SET @SCNT = @SCNT + 1;    
					INSERT INTO #BasicSearchRequirement  (ID,  RequirementID)       
                            SELECT DISTINCT @SCNT, RM.RequirementID      
                            FROM RequirementMaster RM WITH (NOLOCK)    
                                 INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID    
                            WHERE EXISTS(Select 1 from dbo.Split(@StatusID,',') x Where x.Data = RST.StatusID)    
                            AND EXISTS    
										(    
											SELECT 1    
											FROM #BasicSearchRequirement  t   
											WHERE t.RequirementID = rm.RequirementID    
												AND t.ID = (@SCNT - 1) 
										)
                 END;    
                 
    
    
    
             ------ Requirement Job TYpe Wise Search -----------    
    ----Senha 12-04-2022    
			IF @JobTypeID = '0' or @JobTypeID = ''    
			BEGIN    
				SET @JobTypeID = NULL;    
			END    
             IF @JobTypeID IS NOT NULL    
                 BEGIN    
                     SET @SCNT = @SCNT + 1;    
                     INSERT INTO #BasicSearchRequirement (ID,  RequirementID)   
                            SELECT DISTINCT @SCNT, RM.RequirementID     
                            FROM RequirementMaster RM WITH (NOLOCK)    
                            WHERE RM.JobTypeID IN (SELECT CAST(data AS INT) FROM dbo.Split(@JobTypeID,','))    
                            AND EXISTS    
                            (    
                                SELECT 1    
                                FROM #BasicSearchRequirement  t  
                                WHERE t.RequirementID = rm.RequirementID    
												AND t.ID = (@SCNT - 1) 
                            );    
          
                 END;    
             ------ Requirement Date Range Wise Search -----------    
             IF @StartDate IS NOT NULL    
                AND @StartDate <> 0    
                 BEGIN    
                     SET @SCNT = @SCNT + 1;          
                     INSERT INTO #BasicSearchRequirement  (ID,  RequirementID)   
                            SELECT DISTINCT  @SCNT, RM.RequirementID       
                            FROM RequirementMaster RM WITH (NOLOCK)    
                                 INNER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID    
                            WHERE(CONVERT(DATE, RD.CreatedDate) BETWEEN CONVERT(DATE, @StartDate) AND CONVERT(DATE, @EndDate))    
                                 AND EXISTS    
									(    
										SELECT 1    
										FROM #BasicSearchRequirement t   
										WHERE t.RequirementID = rm.RequirementID    
												AND t.ID = (@SCNT - 1) 
									);    
                 END;    
   ------ Account Manager of Requirement Search -----------    
             
      ------ Department of Requirement Search -----------    
             IF @DepartmentID IS NOT NULL    
                AND @DepartmentID <> 0    
			  BEGIN    
                     SET @SCNT = @SCNT + 1;    
                     INSERT INTO #BasicSearchRequirement  (ID,  RequirementID)   
                            SELECT DISTINCT   @SCNT, RM.RequirementID    
                            FROM RequirementMaster RM WITH (NOLOCK)    
                                 WHERE RM.DepartmentID = @DepartmentID  
                                 AND EXISTS    
									(    
										SELECT 1    
										FROM #BasicSearchRequirement t   
										WHERE t.RequirementID = rm.RequirementID    
												AND t.ID = (@SCNT - 1) 
									);    

                 END;    
    
      -------- Cost Center Number of Requirement Search -----------    
     
    
			 -------- Hiring Manager Filter ---------------------    
			 IF @ClientHiringManagerID IS NOT NULL AND @ClientHiringManagerID > 0    
			 BEGIN    
				SET @SCNT = @SCNT + 1;    
				INSERT INTO #BasicSearchRequirement   (ID,  RequirementID)    
				SELECT DISTINCT  @SCNT,   
					RM.RequirementID    
				FROM RequirementMaster RM WITH (NOLOCK)    
			    INNER JOIN RequirementHiringManagerTxn RHM WITH(NOLOCK) ON RM.RequirementID = RHM.RequirementID    
					WHERE RHM.ClientHiringManagerID in (@ClientHiringManagerID)  
						AND EXISTS    
									(    
										SELECT 1    
										FROM #BasicSearchRequirement t   
										WHERE t.RequirementID = rm.RequirementID    
												AND t.ID = (@SCNT - 1) 
									);
			 END    
    
    
             ------ Requirement Hiring Manager Login Wise Search -----------    
             
    --         ;WITH 
				--CTE    
    --              AS (SELECT ROW_NUMBER() OVER(PARTITION BY RequirementID ORDER BY RequirementID) RN,    
    --                         RequirementID    
    --                  FROM #BasicSearchRequirement
				--	  ), ReqList as   
    --                 (
    --                     SELECT DISTINCT CTE.RequirementID, COUNT(RequirementID) OVER() AS TotalCount     
    --                     FROM CTE     
    --                     WHERE RN = @SCNT
				--		 )
				;WITH ReqList as   
                     (
                         SELECT RequirementID, COUNT(RequirementID) OVER() AS TotalCount     
                         FROM #BasicSearchRequirement     
                         WHERE ID = @SCNT
						 )
				INSERT INTO #TempRequirementIDs(RequirementID,TotalCount)  
				SELECT t.RequirementID , t.TotalCount
					FROM ReqList T
					INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = T.RequirementID
					INNER JOIN ClientMaster CM WITH(NOLOCK) ON RM.ClientID = CM.ClientID
					LEFT JOIN JobTitleMaster JM WITH(NOLOCK) ON RM.JobTitleID = JM.JobTitleID
					LEFT OUTER JOIN    
					(    
					 SELECT RequirementID,    
					  MAX(PriorityDateFrom) AS PriorityDateFrom,    
					  IsPriority    
					 FROM RequirementPriorityStartDate WITH (NOLOCK)    
					 WHERE IsPriority = 1    
					 GROUP BY RequirementID,    
					   IsPriority    
					) ReqPriorSort ON ReqPriorSort.RequirementID = RM.RequirementID    
					  ORDER BY CASE    
                          WHEN @OrderBy = 'JobTitleText'    
                               AND @SortBy = 'ASC'    
                          THEN JM.JobTitleText    
                      END ASC,    
                      CASE    
                          WHEN @OrderBy = 'JobTitleText'    
                               AND @SortBy = 'DESC'    
                          THEN JM.JobTitleText    
                      END DESC,    
                      CASE    
                          WHEN @OrderBy = 'ClientName'    
                               AND @SortBy = 'ASC'    
                          THEN CM.ClientName--Nehal Client - Parent-Child    
                      END ASC,    
                      CASE    
                          WHEN @OrderBy = 'ClientName'    
                               AND @SortBy = 'DESC'    
                          THEN CM.ClientName--Nehal Client - Parent-Child    
                      END DESC,    
                      CASE    
                          WHEN @OrderBy = 'RequirementID'    
                               AND (@SortBy = 'DESC')    
                          THEN T.RequirementID    
                      END DESC,    
						CASE    
                          WHEN @OrderBy = 'RequirementID'    
                               AND (@SortBy = 'ASC')    
                          THEN T.RequirementID    
						END ASC,    
                      CASE    
                     WHEN @OrderBy = 'PriorityDateFrom'    
                               AND (@SortBy = 'ASC'    
                                    OR @SortBy IS NULL    
                                    OR @SortBy = '')    
                          THEN PriorityDateFrom    
                      END ASC,    
                      CASE    
                          WHEN @OrderBy = 'PriorityDateFrom'    
                               AND @SortBy = 'DESC'    
                          THEN PriorityDateFrom    
                      END DESC    
                      OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY    
                      OPTION(RECOMPILE);

				 -- Select * from #TempRequirementIDs
		
             ----------- Search Based on All Requirement      
    
    SELECT   RM.RequirementID,    
                    RM.RequirementCode,    
                    RequirementAddress = COALESCE(CM.CityName+', ', '')+COALESCE(SM.StateShortName+' ', '')+ISNULL(ZCM.ZIPCode, ''),    
                    JT.JobTitleText,    
                    CLM.ClientName,    
					CLM.ParentClientID, --Nehal Client - Parent-Child    
                    clm.IsVisible,    
                    RD.CreatedDate,    
                    RD.ModifiedDate,    
                    SearchString = STUFF(    
                         (    
                             SELECT ', '+SearchString    
                             FROM RequirementSearchString RSS WITH (NOLOCK)    
                             WHERE RSS.RequirementID = RM.RequirementID    
                             FOR XML PATH('')    
                         ), 1, 1, ''),    
                    RUC.RequirementUpdateClientText,    
                    RR.BillRateFromClient,    
                    RR.PayRateToCandidate,    
					RR.BillRateFromClientCurrencyID,    
					BillRateFromClientCurrencyCode = (    
						 SELECT ISNULL(    
						  (    
						   SELECT TOP 1 cum.Code FROM CurrencyMaster cum WITH(NOLOCK) 
								WHERE cum.CurrencyID = RR.BillRateFromClientCurrencyID)    
						  , 'USD')    
						 ),    
					RR.PayRateToCandidateCurrencyID,    
					PayRateToCandidateCurrencyCode = (SELECT    
				   ISNULL((SELECT TOP 1    
					 cum.Code    
					FROM CurrencyMaster cum WITH(NOLOCK)    
					WHERE cum.CurrencyID = RR.PayRateToCandidateCurrencyID)    
				   , 'USD')),    
                    RequirementCloseTentativeDate = ISNULL(FORMAT(RM.DueDate, 'MM/dd/yyyy'), FORMAT(RM.RequirementCloseTentativeDate, 'MM/dd/yyyy')),    
                    TentativeDate = FORMAT(RM.TentativeDate, 'MM/dd/yyyy'),    
                    Owners = STUFF(    
                                  (    
                                      SELECT ', '+max(UM.DisplayUserName)    
                                      FROM RequirementAssignTxn RAS WITH (NOLOCK)    
                                           INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RAS.USERID    
                                      WHERE ras.IsRequirementAssignedActive = 1    
                                            AND RAS.RequirementID = RM.RequirementID    
                                             AND ras.CompanyID = 1      
							AND UM.IsActive = 1     
							Group by um.UserEmail    
           
							FOR XML PATH('')    
                                  ), 1, 1, ''),    
     TotalSubmission = (    
      SELECT SUM(TotalSubmission)    
      FROM vw_TotalSubmission TSubmission WITH (NOLOCK)    
      WHERE TSubmission.RequirementID = RM.RequirementID    
       AND ((@CompanyID <> 1    
         AND TSubmission.CompanyID = @CompanyID)    
        OR (@CompanyID = 1    
         AND 1 = 1))    
     ),    
     ReadyToSubmit = (    
      SELECT SUM(RTS.ReadyToSubmit)    
      FROM vw_ReadyToSubmit RTS WITH (NOLOCK)    
      WHERE RTS.RequirementID = RM.RequirementID    
          
       AND ((@CompanyID <> 1    
         AND RTS.CompanyID = @CompanyID)    
        OR (@CompanyID = 1    
         AND 1 = 1))    
     ),    
     ActiveSubmission = (    
      SELECT SUM(ASb.ActiveSubmission)    
      FROM vw_ActiveSubmission ASb WITH (NOLOCK)    
      WHERE ASb.RequirementID = RM.RequirementID    
           
       AND ((@CompanyID <> 1    
         AND ASb.CompanyID = @CompanyID)    
        OR (@CompanyID = 1    
         AND 1 = 1))    
     ),    
                    RequiredSubmission = ISNULL(    
                          (    
                              SELECT(CASE    
                                         WHEN PositionsOpened = 0 OR PositionsOpened IS NULL    
                                         THEN CASE    
                                                  WHEN Slots = 0    
                                                       OR Slots IS NULL    
                                                  THEN 1 - SUM(ISNULL(ASb.ActiveSubmission, 0))    
                               ELSE Slots - SUM(ISNULL(ASb.ActiveSubmission, 0))    
                                              END    
                                         ELSE CASE    
                                                  WHEN Slots = 0    
                                                       OR Slots IS NULL    
                                                  THEN PositionsOpened - SUM(ISNULL(ASb.ActiveSubmission, 0))    
                                                  ELSE(PositionsOpened * Slots) - SUM(ISNULL(ASb.ActiveSubmission, 0))    
                                              END    
                                     END)    
                              FROM vw_ActiveSubmission ASb WITH (NOLOCK)    
                              WHERE ASb.RequirementID = RM.RequirementID    
                                      
         AND ((@CompanyID <> 1    
                                          AND ASb.CompanyID = @CompanyID)    
                                         OR (@CompanyID = 1    
                                             AND 1 = 1))    
                              GROUP BY ASb.RequirementID    
                          ), 0),    
     MailIn =     
     (    
      SELECT COUNT(requirementID)    
      FROM EmailReceiveFromSvcMaster rvc WITH (NOLOCK)    
       LEFT OUTER JOIN EmailReceiveFromSvcRequirement EReq WITH (NOLOCK) ON EReq.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID    
       LEFT OUTER JOIN EmailReceiveFromSvcCandidate rvcCan WITH (NOLOCK) ON rvcCan.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID    
       LEFT OUTER JOIN CandidateMaster cm WITH (NOLOCK) ON cm.CandidateID = rvcCan.CandidateID    
      WHERE RequirementID IS NOT NULL    
       AND RequirementID = rm.RequirementID    
       AND EmailFrom <> 'MicrosoftExchange329e71ec88ae4615bbc36ab6ce41109e@rangam.com'    
         AND RVC.CompanyID = @CompanyID    
     ),    
     MailOut =     
     (    
      SELECT COUNT(requirementID)    
      FROM dbo.vw_EmailToCandidate etc WITH (NOLOCK)    
       LEFT OUTER JOIN EmailToCandidateTxn ETXN WITH (NOLOCK) ON ETXN.EmailToCandidateID = etc.EmailToCandidateID    
      WHERE RequirementID = rm.RequirementID    
        AND ETC.CompanyID = @CompanyID    
     ),                        
                    ReqPriorSort.IsPriority,    
                    IsSearchPriority = ISNULL(ReqPrioritySearch.IsSearchPriority, 0),    
           Approved = CONVERT( BIT, (CASE    
                                                  WHEN RUT.IsTLApproved = 1    
                                                       AND Rut.IsRCApproved = 1    
                                                  THEN 1    
                                                  ELSE 0    
                                              END)),    
                    ST.StatusName,    
                    DueDate = CASE    
                        WHEN RM.DueDate IS NOT NULL    
                        THEN FORMAT(RM.DueDate, 'MM/dd/yyyy')    
                        ELSE '-'    
                    END,    
                    IsPipelineReq = CONVERT(BIT, 0),    
     TotalRejected =    
     (    
      SELECT SUM(vRJT.TotalRejected)    
      FROM vw_TotalRejected vRJT WITH (NOLOCK)    
      WHERE vRJT.RequirementID = RM.RequirementID    
       AND ((@CompanyID <> 1 AND vRJT.CompanyID = @CompanyID)    
        OR (@CompanyID = 1 AND 1 = 1))    
     ),    
                    CallConfirmedOnPriority =    
     (    
      SELECT COUNT(0)    
      FROM Selection S WITH (nolock)    
      LEFT JOIN    
      (    
       SELECT CandidateID,    
        RequirementID,    
        COUNT(0) AS cnt    
       FROM CandidateCallConversationTxn cct WITH (NOLOCK)    
       GROUP BY CandidateID,    
         RequirementID    
      ) CCall ON CCall.CandidateID = s.CandidateID    
       AND CCall.RequirementID = s.RequirementID    
      WHERE s.PriorityID = 1    
       AND s.RequirementID = rm.RequirementID    
       AND CCall.cnt IS NULL    
     ),    
                    RM.CreatedBy,    
                    RM.ModifiedBy,    
                    IfAttachment = (CASE    
                                        WHEN @ClientID = 0    
 OR @ClientID IS NULL    
                                        THEN CASE    
                                                 WHEN EXISTS    
                                   (    
                                       SELECT 1    
                                       FROM RequirementAttachment RA WITH (NOLOCK)    
                                       WHERE RA.RequirementID = RM.RequirementID    
                                   )    
                                                 THEN 1    
                                                 ELSE 0    
                                             END    
                                        ELSE CASE    
                                                 WHEN EXISTS    
                                   (    
                                       SELECT 1    
                                       FROM RequirementAttachment RA WITH (NOLOCK)    
                                            INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RA.RequirementID = RM.RequirementID    
                                            LEFT JOIN ClientUserTxn CUT WITH (NOLOCK) ON RA.CreatedBy = CUT.UserID    
                                       WHERE CUT.ClientID = @ClientID    
                                             AND RM.ClientID = @ClientID    
                                   )    
                                                 THEN 1    
                                                 ELSE 0    
                                             END    
                                    END),    
                    RM.JobTypeID,    
                    'JobType' = JTM.JobTypeText,    
                    RM.ClientJobCode,    
                    HiringManagers = STUFF(    
                                          (    
                                              SELECT CASE    
                                                         WHEN EXISTS    
                                              (    
                                                  SELECT 1    
                                                  FROM DepartmentMaster DM WITH (NOLOCK)    
                                                  WHERE DM.DepartmentID = CHMM.DepartmentID    
                          )    
                                                         THEN ', '+CHMM.ClientHiringManagerName+' - '+    
                                              (    
                                                  SELECT DM.DepartmentName    
                                                  FROM DepartmentMaster DM WITH (NOLOCK)    
                                                  WHERE DM.DepartmentID = CHMM.DepartmentID    
                                              )    
                                                         ELSE ', '+CHMM.ClientHiringManagerName    
                                                     END    
                                              FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)    
             INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK)     
              ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID    
                                              WHERE RM.RequirementID = RHMT.RequirementID    
                                              FOR XML PATH('')    
         ), 1, 1, ''),    
                    RM.PositionsOpened,    
     Department = (    
      SELECT ISNULL(DepartmentName, '')    
      FROM DepartmentMaster WITH (NOLOCK)    
      WHERE DepartmentID = RM.DepartmentID    
     ),    
     rm.IsNationwide,    
     RemoteOptionTypeText = ROTM.DisplayText,    
     ROTM.RemoteOptionTypeID,    
     RM.IsDeleted,    
     PriorityReq = ReqPriorSort.RequirementID,     
     EAIScore = RI.NAI,     
     JAIScore = RI.AAI,     
     LAIScore = RI.TAI,    
     CASE WHEN ISNULL(STSC.SARequirementID,0) <> 0 THEN 'Yes' ELSE 'No' END AS IsCrosspostJob    
     ,(CASE WHEN ISNULL(RR.MinPayRate,0) > 0 THEN RR.MinPayRate ELSE CAST((ISNULL(RR.BillRateFromClient,0) - ISNULL(RR.BillRateFromClient,0)*6/100)/1.4 AS DECIMAL(9,2)) END) AS MinPayRate    
     ,(CASE WHEN ISNULL(RR.MaxPayRate,0) > 0 THEN RR.MaxPayRate ELSE CAST(ISNULL(RR.BillRateFromClient,0)/1.4 AS DECIMAL(9,2)) END) AS MaxPayRate    
     ,PRM.DisplayPayRateTypeText    
     ,(SELECT ISNULL(LST.IsSalaryVisible, 0) FROM LocationSalaryTxn LST WITH(NOLOCK) WHERE LST.CountryID = SM.CountryID    
                        AND LST.StateID = SM.StateID AND ((LST.CityID = 0 AND 1=1) OR (LST.CityID > 0 AND LST.CityID = CM.CityID))    
                    ) AS IsSalaryVisible,    
     CM.CityName, SM.StateName, ZCM.ZIPCode as ZipCode,    
     TLName = (SELECT TOP 1 UM.DisplayUserName FROM UserMaster UM WITH (NOLOCK) WHERE UM.UserID = RUT.TeamLead AND UM.IsActive = 1) ,    
     AMName = (SELECT TOP 1 UM.DisplayUserName FROM UserMaster UM WITH (NOLOCK) WHERE UM.UserID = RUT.AccountManager AND UM.IsActive = 1)    
     ,RM.RequirementDuration       
     ,IsVisibletoSupportProvider =  CASE WHEN EXISTS(Select TOP 1 1 FROM ClientReferralTxn crt WITH(NOLOCK)    
              INNER JOIN ClientReferralStatusTxn CRST WITH(NOLOCK) ON CRST.ClientReferralTxnId = crt.ClientReferralTxnId     
              WHERE crt.ClientID = ISNULL(CLM.ParentClientID,CLM.CLientID) and     
              crt.ReferredbyCompanyID = @CompanyID AND crt.IsActive = 1     
              AND CRST.AssociatedEmployerStatusMasterID = 1)    
              THEN 1     
              ELSE 0 END    
      ,RM.PositionsOpened as TotalPositions
	  ,TotalCount
    FROM #TempRequirementIDs bsm    
    INNER JOIN RequirementMASter RM WITH (NOLOCK) ON bsm.RequirementID = rm.RequirementID    
    LEFT OUTER JOIN JobTypeMaster JTM WITH (NOLOCK) ON RM.JobTypeID = JTM.JobTypeID    
    LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID    
    LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID    
    LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID    
    LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID    
    LEFT OUTER JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID    
    LEFT OUTER JOIN StateMASter SM WITH (NOLOCK) ON CM.StateID = SM.StateID    
    LEFT OUTER JOIN ClientMaster CLM WITH (NOLOCK) ON RM.ClientID = CLM.ClientID    
    LEFT OUTER JOIN ClientAccountType CATM WITH (NOLOCK) ON CATM.ClientAccountTypeID = CLM.ClientAccountTypeID    
    LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID    
    LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID    
    LEFT OUTER JOIN RequirementUpdateClient RUC WITH (NOLOCK) ON RUC.RequirementID = RM.RequirementID    
    LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID    
    LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID    
    LEFT OUTER JOIN StatusMaster ST WITH (NOLOCK) ON RST.StatusID = ST.StatusID --LEFT OUTER JOIN vw_ReadyToSubmit RTS ON RTS.RequirementID = RM.RequirementID    
    LEFT OUTER JOIN RemoteOptionTypeMaster ROTM WITH (NOLOCK) ON RM.RemoteOptionTypeID = ROTM.RemoteOptionTypeID -- Adding remote status | Anthony Mallgren, Feb 2021, CAB 3683    
    LEFT OUTER JOIN RequirementSAToTSCTxn STSC WITH (NOLOCK) ON RM.RequirementID = STSC.SARequirementID -- ADDING FOR CROSSPOST JOBS    
   
    LEFT OUTER JOIN    
    (    
     SELECT RequirementID,    
      MAX(PriorityDateFrom) AS PriorityDateFrom,    
      IsPriority    
     FROM RequirementPriorityStartDate WITH (NOLOCK)    
     WHERE IsPriority = 1    
     GROUP BY RequirementID,    
       IsPriority    
    ) ReqPriorSort ON ReqPriorSort.RequirementID = RM.RequirementID    
    LEFT OUTER JOIN    
    (    
     SELECT RequirementID,    
      IsSearchPriority    
     FROM RequirementPriorityTxn WITH (NOLOCK)    
     WHERE IsSearchPriority = 1    
     GROUP BY RequirementID,    
       IsSearchPriority    
    ) ReqPrioritySearch ON ReqPrioritySearch.RequirementID = RM.RequirementID    
    LEFT OUTER JOIN RequirementIndicator RI ON RM.RequirementID = RI.RequirementID    
    LEFT JOIN PayRateTypeMaster PRM WITH (NOLOCK) ON PRM.PayRateTypeID = RR.PayRateTypeID    
    
 
 




             DROP TABLE #BasicSearchRequirement;    
             DROP TABLE #TempRequirementIDs;    
    --DROP TABLE #tempReqList;    
             SET NOCOUNT OFF;    
         END TRY    
       BEGIN CATCH    
             EXEC uspErrorHandling;    
         END CATCH;    
     END;

GO

