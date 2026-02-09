
CREATE PROCEDURE[dbo].[Usp_SC_AdminHeader_Requirement]    
    
/*=============================================    
--Author  : Ravisha    comc
--Updated On : 01 July 2024    
--Description : Get detail of Admin Header.      
--Parameters : Exec [Usp_SC_AdminHeader_Requirement] 1,NULL,NULL,NULL,1,1095,0,NULL,NULL,NULL, 'JPMC-0001'      
--===========================================================     
DECLARE    
 */      
@PageNo                  INT           = 1,    
@PageSize                INT           = 0,     
@ClientID                INT           = 0,    
@StatusID                VARCHAR(100)  = '1', -- Changes by Vaibhavi Raval - to allow multiple status search on 25 May 2021    
@StartDate               DATETIME      = NULL,    
@EndDate                 DATETIME      = NULL,    
@CompanyID               INT           = 1, --Added by Drashti on 29th May 2017    
@DepartmentID    INT     = 0,    
@CostCenterNumber        VARCHAR(100)  = NULL,    
@RequirementID    INT     = 0,    
@LocationID     VARCHAR(500)  = '1',    
@DepartmentName    VARCHAR(100)  = NULL,    
@LocationName    VARCHAR(1000) = NULL,    
@RequirementCode   VARCHAR(100) = NULL ,  
@SearchText VARCHAR(150)='""' ,             
@FilterText VARCHAR(250)=NULL  ,  
@OrderBy       VARCHAR(50) = 'MultipleSelectionID',              
@SortBy        BIT  = 0  
AS    
     BEGIN    
         BEGIN TRY    
             SET NOCOUNT ON;    
             DECLARE @FirstRec INT, @SCNT INT= 1, @IsKellyUser BIT= 0, @KellyUserID INT= 6300; --, @IsVetsRequirementUser bit = 0        
    DECLARE @ClientIDs VARCHAR(1000) = NULL, @DeptID INT = 0, @CID INT = 0;--, @InHouseClientID INT = 110, @InHouse BIT = 0;    
             SELECT @FirstRec = (@PageNo - 1) * @PageSize;    
     If OBJECT_ID('tempdb..#BasicSearchRequirement') IS NOT NULL    
    BEGIN    
    DROP TABLE #BasicSearchRequirement;    
    END    
     If OBJECT_ID('tempdb..#BasicSearchRequirementID') IS NOT NULL    
    BEGIN    
    DROP TABLE #BasicSearchRequirementID;    
    END    
     If OBJECT_ID('tempdb..#TempRequirementIDs') IS NOT NULL    
    BEGIN    
    DROP TABLE #TempRequirementIDs;    
    END    
             CREATE TABLE #BasicSearchRequirement(ID INT identity(1,1) Primary key, RequirementID INT);    
             CREATE TABLE #BasicSearchRequirementID(ID INT identity(1,1) Primary key, RequirementID INT);    
             CREATE TABLE #TempRequirementIDs(RequirementID INT);    
                 
     IF @LocationID = 'null'    
                OR @LocationID = '0'    
                OR @LocationID = ''    
                OR @LocationID = '1'    
                 BEGIN    
                     SET @LocationID = NULL;    
                 END;    
            DECLARE @tmpLocation TABLE(LocationID INT);    
             IF(@LocationName IS NOT NULL AND @LocationName <> '')    
                 BEGIN    
                     INSERT INTO @tmpLocation(LocationID)    
                            SELECT DISTINCT CM.CityID    
                            FROM CityMaster CM WITH(NOLOCK)     
       INNER JOIN STATEMASTER SM WITH (NOLOCK) ON SM.StateID = CM.StateID    
       INNER JOIN CountryMaster COM WITH (NOLOCK) ON SM.StateID = COM.CountryID    
       WHERE CONCAT(LTRIM(RTRIM(CM.CityName)),', ',LTRIM(RTRIM(SM.StateShortName)),' ', LTRIM(RTRIM(COM.CountryShortName)))    
        IN (select replace(Data,'!~!',',') from dbo.split(@LocationName, ',') )    
                 END;    
             --ELSE    
             --    BEGIN    
             --        INSERT INTO @tmpLocation(LocationID)    
             --               SELECT DISTINCT CityID    
             --               FROM CityMaster WITH (NOLOCK);    
             --    END;    
                DECLARE @tblCondition as table(id int,data varchar(50))              
    DECLARE @Condition INT,@ColumnName varchar(50),@Value varchar(50)              
              
    INSERT INTO @tblCondition (ID,data)              
    SELECT id,data FROM dbo.split(@FilterText,'_')               
                
    SELECT @Condition=data FROM @tblCondition WHERE Id=2              
    SELECT @ColumnName=data FROM @tblCondition  WHERE Id=1              
    SELECT @Value=data FROM @tblCondition  WHERE Id=3              
      
	  IF (@SearchText IS NULL OR LTRIM(RTRIM(@SearchText)) = '')
		BEGIN
		    SET @SearchText = '""'
		END
	  ELSE
		BEGIN
		    SET @SearchText = '"' + @SearchText + '"'
		END
        
    IF(@Value IS NULL)              
     BEGIN              
   SET @Value='""'              
     END              
    ELSE              
     BEGIN              
   SET @Value='"'+@value+'"'              
     END             
  
             
                     SET @CompanyID = 1;  
    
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
    
     IF @ClientID > 0    
    BEGIN    
     select @CID = ISNULL(ClientID,-1) from ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID     
     --IF @CID = @InHouseClientID    
     --BEGIN    
     -- SET @Inhouse = 1    
     --END    
     SET @ClientID = @CID;    
    END    
    ELSE     
    BEGIN    
     SELECT @ClientIDs = STUFF((SELECT ',' + CAST(CMSP.ClientID as VARCHAR)    
          FROM clientAtsTxn CMSP WITH(NOLOCK)    
          INNER JOIN ClientMaster CM WITH(NOLOCK) ON CMSP.ClientID = CM.ClientID    
          GROUP BY CMSP.ClientID    
          FOR XML PATH(''), TYPE).value('text()[1]','NVARCHAR(max)'), 1, LEN(','), '')    
    END    
    
    IF @DepartmentName IS NOT NULL AND @DepartmentName <> ''    
    BEGIN    
     SET @DeptID = (SELECT DepartmentID FROM DepartmentMaster WITH(NOLOCK) WHERE DepartmentName = @DepartmentName)    
    END    
    
    IF @RequirementCode IS NOT NULL AND @RequirementCode <> ''    
    BEGIN    
     SELECT @RequirementID = RequirementID FROM RequirementMaster WITH(NOLOCK) WHERE RequirementCode = @RequirementCode    
    END    
    
                    INSERT INTO #BasicSearchRequirementID(RequirementID)    
      SELECT DISTINCT    
             RM.RequirementID    
      FROM RequirementMaster RM WITH (NOLOCK)    
      WHERE RM.CompanyID = @CompanyID    
       AND (((@CID IS NULL     
                         OR @CID = 0) --AND RM.ClientID <> 110    
                        AND (@ClientIDs IS NOT NULL AND @ClientIDs <> '' AND RM.ClientID IN    
       (    
        SELECT Data    
        FROM dbo.Split(@ClientIDs, ',')    
       )))    
                       OR ((@CID IS NOT NULL    
                            AND @CID > 0 )--AND @CID <> @InHouseClientID)    
                           AND RM.ClientID = @CID))    
        --        AND ((@Inhouse>0 AND 1=1)    
        --OR( @Inhouse=0 AND     
        --(RM.ClientID<>@InHouseClientID)))            
                  
                    
             INSERT INTO #BasicSearchRequirement(RequirementID)    
             SELECT DISTINCT RequirementID    
                    FROM #BasicSearchRequirementID;    
      
    ------ Requirement Wise Search -----------    
             IF @RequirementID IS NOT NULL    
                AND @RequirementID <> 0    
                 BEGIN    
                     INSERT INTO #BasicSearchRequirement(RequirementID)    
                            SELECT DISTINCT    
                                   RM.RequirementID    
                            FROM RequirementMaster RM WITH (NOLOCK)    
                            WHERE RM.RequirementID = @RequirementID;                                  
     SET @SCNT = @SCNT + 1;    
                 END;    
    
              
    
             ------------ Filter Requirement Criterias...............    
    
     
                 
    ------ Location Wise Search -----------    
             IF (@LocationName IS NOT NULL AND @LocationName <> '')    
                 BEGIN    
      --PRINT @LocationName    
                     INSERT INTO #BasicSearchRequirement(RequirementID)    
                            SELECT DISTINCT    
                                   RM.RequirementID    
                            FROM RequirementMaster RM WITH (NOLOCK)    
        LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID    
        LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID    
                             WHERE CONCAT(LTRIM(RTRIM(ReqLocation.City)),', ',LTRIM(RTRIM(ReqLocation.StateShortName)),' ', LTRIM(RTRIM(ReqLocation.CountryShortName))) IN    
        (SELECT replace(Data,'!~!',',') FROM dbo.Split(@LocationName, ','));                                   
                     SET @SCNT = @SCNT + 1;    
                 END;    
                   
             ------ Requirement Status Wise Search -----------    
             IF @StatusID = '0'    
    BEGIN    
    SET @StatusID = NULL;    
    END    
             IF @StatusID IS NOT NULL    
                 BEGIN    
                     INSERT INTO #BasicSearchRequirement(RequirementID)    
                            SELECT DISTINCT    
                                   RM.RequirementID    
                            FROM RequirementMaster RM WITH (NOLOCK)    
                                 INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID    
                            WHERE    
                            RST.StatusID IN (SELECT CAST(data AS INT) FROM dbo.Split(@StatusID,','))                              
                            AND EXISTS    
                            (    
                                SELECT 1    
                                FROM #BasicSearchRequirementID    
                                WHERE RequirementID = rm.RequirementID    
                            );    
                     SET @SCNT = @SCNT + 1;    
                 END;    
             ELSE    
             IF @StatusID IS NULL    
                 BEGIN    
                     INSERT INTO #BasicSearchRequirement(RequirementID)    
                            SELECT DISTINCT    
                                   RM.RequirementID    
                            FROM RequirementMaster RM WITH (NOLOCK)    
                                 INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID    
                            WHERE RST.StatusID <> 10    
                                  AND EXISTS    
                            (    
                                SELECT 1    
                                FROM #BasicSearchRequirementID    
                                WHERE RequirementID = rm.RequirementID    
                            );    
                     SET @SCNT = @SCNT + 1;    
                 END;    
             ------ Requirement Date Range Wise Search ----------- SElect top 10 * from RequirementDates    
             IF @StartDate IS NOT NULL    
                AND @StartDate <> 0    
                 BEGIN    
                     INSERT INTO #BasicSearchRequirement(RequirementID)    
                            SELECT RD.RequirementID    
                            FROM RequirementDates RD WITH (NOLOCK)      
                            WHERE (CAST(RD.ModifiedDate AS DATE) BETWEEN CAST( @StartDate  AS DATE) AND CAST( @EndDate AS DATE))    
                              AND EXISTS (    
                                SELECT 1    
                                FROM #BasicSearchRequirementID t WITH(NOLOCK)    
                                WHERE t.RequirementID = RD.RequirementID)    
       UNION     
    
       SELECT RD.RequirementID    
                            FROM  RequirementDates RD WITH (NOLOCK)     
                            WHERE (CAST(RD.CreatedDate AS DATE) BETWEEN CAST( @StartDate  AS DATE) AND CAST( @EndDate AS DATE))    
                              AND EXISTS (    
                                SELECT 1    
                                FROM #BasicSearchRequirementID t WITH(NOLOCK)    
                                WHERE t.RequirementID = RD.RequirementID);    
    
             
                     SET @SCNT = @SCNT + 1;    
                 END;    
                 
                 
      ------ Department of Requirement Search -----------    
             IF @DeptID IS NOT NULL    
                AND @DeptID <> 0    
                 BEGIN    
                     INSERT INTO #BasicSearchRequirement(RequirementID)    
                            SELECT DISTINCT    
                                   RM.RequirementID    
                            FROM RequirementMaster RM WITH (NOLOCK)    
                                 WHERE RM.DepartmentID = @DeptID    
                     SET @SCNT = @SCNT + 1;    
                 END;    
    
      ------ Cost Center Number of Requirement Search -----------    
             IF @CostCenterNumber IS NOT NULL    
                AND @CostCenterNumber <> ''    
                 BEGIN    
                     INSERT INTO #BasicSearchRequirement(RequirementID)    
                            SELECT DISTINCT    
                                   RM.RequirementID    
                            FROM RequirementMaster RM WITH (NOLOCK)    
                                 WHERE RM.CostCenterNumber = @CostCenterNumber    
                     SET @SCNT = @SCNT + 1;    
                 END;    
    
    
             ------ Requirement Hiring Manager Login Wise Search -----------    
                
             WITH CTE    
                  AS (SELECT ROW_NUMBER() OVER(PARTITION BY RequirementID ORDER BY RequirementID) RN,    
                             RequirementID    
                      FROM #BasicSearchRequirement)    
                  INSERT INTO #TempRequirementIDs    
                         SELECT DISTINCT CTE.RequirementID    
                         FROM CTE    
                         WHERE RN = @SCNT;    
        
    IF @PageSize = 0    
    BEGIn    
    SELECT @PageSize = COUNT(0) FROM #TempRequirementIDs    
    END    
    
    -------------------------------------------------------------------------------------------------------------------    
    -- Revised: By Vaibhavi Raval on 3 Oct 2022 - 8141 BUG Fix    
    -------------------------------------------------------------------------------------------------------------------    
    DECLARE @newReqHired INT = 0, @activeReqPos INT = 0, @activePos INT = 0     
        
    SELECT @newReqHired = COUNT(DISTINCT vn.MultipleSelectionID)    
             FROM [VW_NewReqTotHired] vn    
                  LEFT JOIN @tmpLocation tt ON tt.LocationID = vn.CityID    
             WHERE  ((vn.CompanyID = @CompanyID))    
                    AND (((@ClientID IS NULL    
                         OR @ClientID = 0)    
                        AND (@ClientIDs IS NOT NULL AND @ClientIDs <> '' AND vn.ClientID IN    
       (    
        SELECT Data    
        FROM dbo.Split(@ClientIDs, ',')    
       )))    
                       OR ((@ClientID IS NOT NULL    
                            AND @ClientID > 0)    
                           AND vn.ClientID = @ClientID))    
     --AND  ((@Inhouse>0 AND 1=1)    
     --   OR( @Inhouse=0 AND     
     --   vn.ClientID<>@InHouseClientID ))                     
    
    SELECT @activeReqPos =  ISNULL(SUM(PositionsOpened), 0)    
             FROM dbo.RequirementMaster RM WITH (NOLOCK)    
                  LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID    
                  LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID    
             WHERE EXISTS    
             (    
                 SELECT 1    
                 FROM RequirementStatusTxn WITH (NOLOCK)    
                 WHERE StatusID in (1)    
                       AND RM.RequirementID = RequirementStatusTxn.RequirementID    
             )    
                  AND ((RM.CompanyID = @CompanyID))    
                   AND (((@ClientID IS NULL    
                         OR @ClientID = 0)    
                        AND (@ClientIDs IS NOT NULL AND @ClientIDs <> '' AND RM.ClientID IN    
       (    
        SELECT Data    
        FROM dbo.Split(@ClientIDs, ',')    
       )))    
                       OR ((@ClientID IS NOT NULL    
                            AND @ClientID > 0)    
                           AND RM.ClientID = @ClientID))    
     --AND  ((@Inhouse>0 AND 1=1)    
     --   OR( @Inhouse=0 AND     
     --   RM.ClientID<>@InHouseClientID ))    
    
   SET @activePos = @activeReqPos - @newReqHired    
   -------------------------------------------------------------------------------------------------------------------    
   -- End Revised: By Vaibhavi Raval on 3 Oct 2022 - 8141 BUG Fix    
   -------------------------------------------------------------------------------------------------------------------    
    
    
    --------    
    --select * from #TempRequirementIDs    
             ----------- Search Based on All Requirement      
   ;WITH CTE AS (    
    SELECT DISTINCT RM.RequirementID,    
                    RM.RequirementCode,    
                    JobLocation = COALESCE(CM.CityName+', ', '')+COALESCE(SM.StateShortName+' ', '')+ISNULL(ZCM.ZIPCode, ''),    
                    JT.JobTitleText,    
                    CLM.ClientName,    
                    --clm.IsVisible,    
     0 AS IsVisible,    
                    RD.CreatedDate,    
                    RD.ModifiedDate,    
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
                    DueDate = CASE    
                        WHEN RM.DueDate IS NOT NULL    
                        THEN FORMAT(RM.DueDate, 'MM/dd/yyyy')    
                        ELSE '-'    
                    END,    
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
             CASE WHEN @StatusID IN ('1') THEN    
             0    
                         ELSE RM.PositionsOpened END AS PositionsOpened,    
                    RM.PositionsOpened as RequirementPositionsOpened,    
     JobDepartment = (    
      SELECT ISNULL(DepartmentName, '')    
      FROM DepartmentMaster WITH (NOLOCK)    
      WHERE DepartmentID = RM.DepartmentID    
     )     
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
  WHERE 
  (
    @SearchText = '""'
    OR (
        @SearchText <> '""' AND 
        (CONTAINS(RM.RequirementCode, @SearchText) OR CONTAINS(JT.JobTitleText, @SearchText))
    )
)
     --for filtrabl grid option              
     AND ((@Value='""' AND 1=1)              
      OR (@Value<>'""' AND @Condition=2 AND @ColumnName='JobTitleText' AND Contains(JT.JobTitleText,@value))              
      OR (@Value<>'""' AND @Condition=2 AND @ColumnName='RequirementCode' AND Contains(Rm.RequirementCode ,@value))              
                    
      OR (@Value<>'""' AND @Condition=1 AND @ColumnName='JobTitleText' AND JT.JobTitleText=@value)              
      OR (@Value<>'""' AND @Condition=1 AND @ColumnName='RequirementCode' AND Rm.RequirementCode=@value)              
              
      OR (@Value<>'""' AND @Condition=10 AND @ColumnName='JobTitleText' AND JT.JobTitleText<>@value)              
      OR (@Value<>'""' AND @Condition=10 AND @ColumnName='RequirementCode' AND Rm.RequirementCode<>@value))  
    )    
             SELECT *,COUNT(RequirementID) OVER() AS TotalCount,    
    --WHEN @TileID NOT IN (1,2,5,6,3,4,9,10,13,14,0) THEN SUM(PositionsOpened) OVER()     
    CASE WHEN @StatusID IN ('1') THEN    
                        @activePos    
                         ELSE SUM(PositionsOpened) OVER() END AS TotalPositions FROM CTE                 
             ORDER BY    
    CASE              
      WHEN @OrderBy = 'JobTitleText' AND @SortBy = 0              
                    THEN JobTitleText              
                END ASC,              
    CASE              
                    WHEN @OrderBy = 'JobTitleText' AND @SortBy = 1              
                    THEN JobTitleText              
       END DESC,              
                CASE              
                    WHEN @OrderBy = 'ClientName' AND @SortBy = 0              
  THEN ClientName              
                END ASC,              
                CASE              
                    WHEN @OrderBy = 'ClientName' AND @SortBy = 1              
                    THEN ClientName              
                END DESC,              
                CASE              
                    WHEN @OrderBy = 'RequirementID' AND @SortBy = 1              
                    THEN RequirementID              
                END DESC,              
                CASE              
                    WHEN @OrderBy = 'RequirementID' AND @SortBy = 0              
                    THEN RequirementID              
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
    If OBJECT_ID('tempdb..#BasicSearchRequirement') IS NOT NULL    
    BEGIN    
    DROP TABLE #BasicSearchRequirement;    
    END    
     If OBJECT_ID('tempdb..#BasicSearchRequirementID') IS NOT NULL    
    BEGIN    
    DROP TABLE #BasicSearchRequirementID;    
    END    
     If OBJECT_ID('tempdb..#TempRequirementIDs') IS NOT NULL    
    BEGIN    
    DROP TABLE #TempRequirementIDs;    
    END    
    
         
         END CATCH;    
     END;

GO

