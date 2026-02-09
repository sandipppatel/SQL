
CREATE PROCEDURE [Usp_SC_Overall_Program_Activities_Requirement]

/*=============================================
 Author			: Haresh Kyada
 Create date	: 03/07/2022
 Description	: get the requirement details based on count					
 EXEC [Usp_SC_Overall_Program_Activities_Requirement] 
	@PageNo                  = 1,
	@PageSize                = 0,
	@ClientID                = 110,
	@RequirementID			 = 0,
	@StatusID                = '3',
	@LocationID				 = null,
	@StartDate               = '01/01/2019',
	@EndDate                 = '12/31/2022',
	@CompanyID               = 1,
	@OrderBy                 = 'RequirementID',
	@SortBy                  = 0	,
	@SearchText =NULL,
	@FilterText =NULL

 =============================================
 */
@PageNo INT=1,
@PageSize INT=0,
@ClientID INT= 0,
@RequirementID INT=0,
@StatusID VARCHAR(100)=NULL,
@LocationID VARCHAR(1000)=NULL,
@StartDate DATETIME=NULL,
@EndDate DATETIME=NULL,
@CompanyID INT=1,
@OrderBy VARCHAR(50)   = 'RequirementID',
@SortBy BIT = 0 ,--Asc=0 ,desc=1,
@SearchText VARCHAR(250)=NULL,
@FilterText VARCHAR(250)=NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
            
			DECLARE @FirstRec INT, @SCNT INT= 1, @IsKellyUser BIT= 0, @KellyUserID INT= 6300; --, @IsVetsRequirementUser bit = 0    
			DECLARE @ClientIDs VARCHAR(1000) = NULL, @DeptID INT = 0, @CID INT = 0, @InHouseClientID INT = 110, @InHouse BIT = 0;
             
			DECLARE @tblCondition as table(id int,data varchar(50))
			DECLARE @Condition INT,@ColumnName varchar(50),@Value varchar(50)

			INSERT INTO @tblCondition (ID,data)
			SELECT id,data FROM dbo.split(@FilterText,'_') 
		
			SELECT @Condition=data FROM @tblCondition WHERE Id=2
			SELECT @ColumnName=data FROM @tblCondition  WHERE Id=1
			SELECT @Value=data FROM @tblCondition  WHERE Id=3

			IF(@SearchText IS NULL)
				SET @SearchText=@Value

			
			SELECT @FirstRec = (@PageNo - 1) * @PageSize;

            CREATE TABLE #BasicSearchRequirement(RequirementID INT);
            CREATE TABLE #BasicSearchRequirementID(RequirementID INT);
            CREATE TABLE #TempRequirementIDs(RequirementID INT);
             
			IF @ClientID > 0
				BEGIN
					SELECT @CID = ISNULL(ClientID,-1) FROM ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID 					
					SET @ClientID = @CID						
				END

			DECLARE @tmpLocation TABLE(LocationID INT);
			DECLARE @tmpReqStatus TABLE(StatusID INT);	
				 
			IF(@StartDate IS NULL)
				BEGIN
					SET @StartDate=GETDATE()
				END
			IF(@EndDate IS NULL)
				BEGIN
					SET @EndDate=GETDATE()
				END

			SET @StartDate =DATEADD(D, DATEDIFF(d, 0, @StartDate), 0)					
			SET @EndDate = DATEADD(ms, 86399997, @EndDate);
 
            IF(@LocationID IS NOT NULL OR LEN(@LocationID)>0 )
                BEGIN
                    INSERT INTO @tmpLocation(LocationID)
                    SELECT SM.StateID FROM dbo.Split(@LocationID, ',') a
					INNER JOIN statemaster sm WITH(NOLOCK)
						ON sm.statename=a.data
                END
            ELSE
                BEGIN
                    INSERT INTO @tmpLocation(LocationID)
					SELECT StateID FROM StateMAster WITH (NOLOCK)
                END
            
			IF(@StatusID IS NOT NULL OR LEN(@StatusID)>0 )
                BEGIN
                    INSERT INTO @tmpReqStatus(StatusID)
                    SELECT data FROM dbo.Split(@StatusID, ',') 					
                END
            ELSE
                BEGIN
                    INSERT INTO @tmpReqStatus(StatusID)
					SELECT StatusID FROM StatusMaster WITH (NOLOCK) WHERE StatusID IN(10)
                END
			
             IF @CompanyID = 0 OR @CompanyID IS NULL
                 BEGIN
                     SET @CompanyID = 1;
                 END;

			
            INSERT INTO #BasicSearchRequirementID
			SELECT DISTINCT RM.RequirementID
			FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
				INNER JOIN @tmpReqStatus ts ON ts.StatusID=RST.StatusID
				LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID
                LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.StateID
				INNER JOIN RequirementDates RD WITH (NOLOCK) ON RM.RequirementID = RD.RequirementID
			WHERE RM.CompanyID = @CompanyID
				AND RM.ClientID=@ClientID
				AND RD.CreatedDate>=@StartDate AND  RD.CreatedDate<=@EndDate
				--AND NOT EXISTS
				--	( SELECT 1 FROM RequirementPipelinetxn WITH (NOLOCK)
    --                  WHERE PipeLinedRequirementID = RM.RequirementID)		  
            
			
			    
            INSERT INTO #BasicSearchRequirement
			SELECT DISTINCT * FROM #BasicSearchRequirementID;
            
			CREATE NONCLUSTERED INDEX IX_BasicSearchRequirementID_RequirementID ON #BasicSearchRequirementID(RequirementID DESC);
		
			 ------ Requirement Wise Search -----------
            IF @RequirementID IS NOT NULL AND @RequirementID <> 0
				BEGIN
					INSERT INTO #BasicSearchRequirement
                    SELECT DISTINCT RM.RequirementID
					FROM RequirementMaster RM WITH (NOLOCK)
					INNER JOIN #BasicSearchRequirementID TR 
						ON TR.RequirementID=RM.RequirementID
                    WHERE RM.RequirementID = @RequirementID;                              
                    
					SET @SCNT = @SCNT + 1;
				END;

             ------------Basic Search 
            IF(@SearchText IS NOT NULL AND @SearchText <> '')
				BEGIN
					INSERT INTO #BasicSearchRequirement WITH(TABLOCKX)
                    SELECT RM.RequirementID
						FROM RequirementSearchString RM WITH (NOLOCK)
						INNER JOIN #BasicSearchRequirementID TR 
							ON TR.RequirementID=RM.RequirementID
						WHERE CONTAINS(SearchString, @SearchText)
							
					UNION
					SELECT RM.RequirementID
						FROM RequirementMASter RM WITH (NOLOCK)
						INNER JOIN #BasicSearchRequirementID TR 
							ON TR.RequirementID=RM.RequirementID
                        WHERE CONTAINS((RequirementCode,
								RequirementJobDescription,
                                ClientJobCode,
                                ActualRequirement), @SearchText)
						    
					UNION
                    SELECT RM.RequirementID
						FROM RequirementMASter RM WITH (NOLOCK)
							INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
							INNER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
							INNER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
							INNER JOIN #BasicSearchRequirementID TR  ON TR.RequirementID=RM.RequirementID
                        WHERE CONTAINS(ZipCode, @SearchText)
							
					UNION
                    SELECT RM.RequirementID
						FROM RequirementMASter RM WITH (NOLOCK)
							INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
							INNER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
							INNER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
							INNER JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID
							INNER JOIN #BasicSearchRequirementID TR  ON TR.RequirementID=RM.RequirementID
							INNER JOIN #BasicSearchRequirementID TR  ON TR.RequirementID=RM.RequirementID
						WHERE CONTAINS(CityName, @SearchText)
							
					UNION
                    SELECT RM.RequirementID FROM RequirementMASter RM WITH (NOLOCK) 
						INNER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID
						INNER JOIN #BasicSearchRequirementID TR  ON TR.RequirementID=RM.RequirementID
                        WHERE CONTAINS(JobTitleText, @SearchText)							
					UNION
                    SELECT RM.RequirementID
						FROM RequirementMASter RM WITH (NOLOCK)
							INNER JOIN ClientMaster CMst ON RM.ClientID = CMst.ClientID
							INNER JOIN #BasicSearchRequirementID TR  ON TR.RequirementID=RM.RequirementID
                        WHERE CONTAINS(ClientName, @SearchText)
							
                     SET @SCNT = @SCNT + 1;
                 END;

             ------ Location Wise Search -----------
			IF(@LocationID IS NOT NULL AND @LocationID <> '')
				BEGIN
					INSERT INTO #BasicSearchRequirement
					SELECT DISTINCT RM.RequirementID
						FROM RequirementMaster RM WITH (NOLOCK)
							INNER JOIN #BasicSearchRequirementID TR  ON TR.RequirementID=RM.RequirementID
							LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID
							LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.StateID
                        WHERE (ReqLocation.StateName IN (SELECT Data FROM dbo.Split(@LocationID, ',')));                              
                     SET @SCNT = @SCNT + 1;
                 END;
			            
              
         
            ;WITH CTE AS (SELECT ROW_NUMBER() OVER(PARTITION BY RequirementID ORDER BY RequirementID) RN
				,RequirementID
				FROM #BasicSearchRequirement
			)
			
			INSERT INTO #TempRequirementIDs
            SELECT DISTINCT CTE.RequirementID
            FROM CTE
            WHERE RN = @SCNT;
			
			IF @PageSize = 0
				BEGIN
					SELECT @PageSize = COUNT(0) FROM #TempRequirementIDs
				END
			 ----------- Search Based on All Requirement  
			;WITH Temp AS (
				SELECT DISTINCT RM.RequirementID,
                    RM.RequirementCode,
                    RequirementAddress = COALESCE(CM.CityName+', ', '')+COALESCE(SM.StateShortName+' ', '')+ISNULL(ZCM.ZIPCode, ''),
                    JT.JobTitleText,
                    CLM.ClientName,
                    0 AS IsVisible,
                    CreatedDate=FORMAT(RD.CreatedDate, 'MM/dd/yyyy'),
					ModifiedDate=FORMAT(RD.ModifiedDate, 'MM/dd/yyyy'),
                    SearchString = STUFF(
                         (
                             SELECT ', '+SearchString
                             FROM RequirementSearchString RSS WITH (NOLOCK)
                             WHERE RSS.RequirementID = RM.RequirementID
                             FOR XML PATH('')
                         ), 1, 1, ''),
                    RR.BillRateFromClient,
                    RR.PayRateToCandidate,					
                    Owners = STUFF(
                                  (
                                      SELECT ', '+UM.DisplayUserName
                                      FROM RequirementAssignTxn RAS WITH (NOLOCK)
                                           INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RAS.USERID
                                      WHERE ras.IsRequirementAssignedActive = 1
                                            AND RAS.RequirementID = RM.RequirementID
                                            AND ras.CompanyID = 1  
                                      --                                AND (ras.CompanyID=1  
                                      --or ras.CompanyID = @CompanyID)
                                      FOR XML PATH('')
                                  ), 1, 1, ''),
                    Approved = CONVERT( BIT, (CASE
                                                  WHEN RUT.IsTLApproved = 1
                                                       AND Rut.IsRCApproved = 1
                                                  THEN 1
                                                  ELSE 0
                                              END)),
                    ST.StatusName,
                    DueDate = FORMAT(RM.DueDate, 'MM/dd/yyyy'),
                    RM.CreatedBy,
                    RM.ModifiedBy,
                    RM.JobTypeID,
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
                                                   INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID
                                              WHERE RM.RequirementID = RHMT.RequirementID
                                              FOR XML PATH('')
                                          ), 1, 1, ''),
                    TotalPositions=RM.PositionsOpened,
					DepartmentName = ISNULL(DepartmentName, ''),
					RequirementOpenDate=CONVERT(VARCHAR(12),RequirementOpenDate,101),
					RemoteOptionTypeText = CASE WHEN IsRemoteLocation=1 THEN 'Yes' ELSE 'NO' END,
					RequirementDuration
				FROM #TempRequirementIDs bsm
				INNER JOIN RequirementMASter RM WITH (NOLOCK) ON bsm.RequirementID = rm.RequirementID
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
				LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID
				LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
				LEFT OUTER JOIN StatusMaster ST WITH (NOLOCK) ON RST.StatusID = ST.StatusID 				
				LEFT JOIN DepartmentMaster DM WITH(NOLOCK) ON DM.DepartmentID=RM.DepartmentID
				)
				
             SELECT *,COUNT(RequirementID) OVER() AS TotalCount FROM Temp             
             ORDER BY CASE
                          WHEN @OrderBy = 'RequirementCode'
                               AND @SortBy = 0
                          THEN RequirementCode
                      END ASC,
                      CASE
                          WHEN @OrderBy = 'RequirementCode'
                               AND @SortBy = 1
                          THEN RequirementCode
                      END DESC,
                      CASE
                          WHEN @OrderBy = 'JobTitleText'
                               AND @SortBy = 0
                          THEN JobTitleText
                      END ASC,
                      CASE
                          WHEN @OrderBy = 'JobTitleText'
                               AND @SortBy = 1
                          THEN JobTitleText
                      END DESC,
					  CASE
                          WHEN @OrderBy = 'HiringManagers'
                               AND @SortBy = 0
                          THEN HiringManagers
                      END ASC,
                      CASE
                          WHEN @OrderBy = 'HiringManagers'
                               AND @SortBy = 1
                          THEN HiringManagers
                      END DESC,
					  CASE
                          WHEN @OrderBy = 'DepartmentName'
                               AND @SortBy = 0
                          THEN DepartmentName
                      END ASC,
                      CASE
                          WHEN @OrderBy = 'DepartmentName'
                               AND @SortBy = 1
                          THEN DepartmentName
                      END DESC,
					  CASE
                          WHEN @OrderBy = 'StatusName'
                               AND @SortBy = 0
                          THEN StatusName
                      END ASC,
                      CASE
                          WHEN @OrderBy = 'StatusName'
                               AND @SortBy = 1
                          THEN StatusName
                      END DESC,
					  CASE
                          WHEN @OrderBy = 'CreatedDate'
                               AND @SortBy = 0
                          THEN CreatedDate
                      END ASC,
                      CASE
                          WHEN @OrderBy = 'CreatedDate'
                               AND @SortBy = 1
                          THEN CreatedDate
                      END DESC,
					  CASE
                          WHEN @OrderBy = 'RequirementOpenDate'
                               AND @SortBy = 0
                          THEN RequirementOpenDate
                      END ASC,
                      CASE
                          WHEN @OrderBy = 'RequirementOpenDate'
                               AND @SortBy = 1
                          THEN RequirementOpenDate
                      END DESC,
					  CASE
                          WHEN @OrderBy = 'RequirementDuration'
                               AND @SortBy = 0
                          THEN RequirementDuration
                      END ASC,
                      CASE
                          WHEN @OrderBy = 'RequirementDuration'
                               AND @SortBy = 1
                          THEN RequirementDuration
                      END DESC,
					  CASE
                          WHEN @OrderBy = 'BillRateFromClient'
                               AND @SortBy = 0
                          THEN BillRateFromClient
                      END ASC,
                      CASE
                          WHEN @OrderBy = 'BillRateFromClient'
                               AND @SortBy = 1
                          THEN BillRateFromClient
                      END DESC,
					  CASE
                          WHEN @OrderBy = 'RemoteOptionTypeText'
                               AND @SortBy = 0
                          THEN RemoteOptionTypeText
                      END ASC,
                      CASE
                          WHEN @OrderBy = 'RemoteOptionTypeText'
                               AND @SortBy = 1
                          THEN RemoteOptionTypeText
                      END DESC,
					  CASE
                          WHEN @OrderBy = 'TotalPositions'
                               AND @SortBy = 0
                          THEN TotalPositions
                      END ASC,
                      CASE
                          WHEN @OrderBy = 'TotalPositions'
                               AND @SortBy = 1
                          THEN TotalPositions
                      END DESC


                     
             OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY
             OPTION(RECOMPILE);
             DROP TABLE #BasicSearchRequirement;
             DROP TABLE #BasicSearchRequirementID;
             DROP TABLE #TempRequirementIDs;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

