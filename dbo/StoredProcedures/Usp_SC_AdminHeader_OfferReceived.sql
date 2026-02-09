   
CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_OfferReceived]        
        
/*        
Author      : Ravisha        
Created On  : 17 May 2024        
Description : AdminHeader Offer received        
*/

/*----------------------------------------------------------------------------------------------------
Update History :-
----------------------------------------------------------------------------------------------------
| SrNo | UpdatedDate | UpdatedBy     | Description                                         |
|------|-------------|---------------|-----------------------------------------------------|
| 1    | 06/06/2025  | Brijesh       | Pfizer dashboard issue resolved                     |
| 2    | 06/08/2025  | Haresh Kyada  | Added Pfizer ClientID-based conditional filter logic |
============================================================================================
Pfizer ClientID Logic:
1. Retrieve PfizerClientID from AppConfig for CompanyID = 1.
2. If @ClientID = PfizerClientID, enforce: RM.CompanyID = 14 (Pfizer-specific).
3. Else (for other clients), allow all (1 = 1).
4. Ensure RM.ClientID = @ClientID always.
============================================================================================*/

 --DECLARE      
@PageNo         INT      = 1,        
@PageSize       INT      = 10,      
@StartDate      DATETIME = NULL,        
@EndDate        DATETIME = NULL,        
@LocationID    VARCHAR(1000) = '0',        
@CompanyID      INT      = 0,        
@ClientID       INT      = 0,        
@RequirementID  INT      = 0,         
@DepartmentID   INT   = 0,        
@CostCenterNumber  VARCHAR(100) = NULL,      
@OrderBy       VARCHAR(50) = 'MultipleSelectionID',                  
@SortBy        BIT  = 0,       
@SearchText VARCHAR(150)='""' ,                 
@FilterText VARCHAR(250)=NULL        
AS        
     BEGIN        
         BEGIN TRY        
             SET NOCOUNT ON;   
			   DECLARE @PfizerID INT=0
			 select @PfizerID=KeyValue FROM AppConfig WITH(NOLOCK) WHERE keytext='PfizerClientID' AND CompanyID=1  


             IF @PageSize IS NULL        
                 BEGIN        
                     SET @PageSize = 10;        
                 END;        
             DECLARE @firstRecord INT;        
             SET @firstRecord = (@pageNo - 1) * @pageSize;        
             IF @StartDate IS NULL        
                 BEGIN        
                     SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()));        
                 END;        
             IF @EndDate IS NULL        
                 BEGIN        
                     SET @EndDate = GETDATE();        
                 END;       
           
   DECLARE @tblCondition as table(id int,data varchar(50))                  
    DECLARE @Condition INT,@ColumnName varchar(50),@Value varchar(50)                  
                  
    INSERT INTO @tblCondition (ID,data)                  
    SELECT id,data FROM dbo.split(@FilterText,'_')                   
                    
    SELECT @Condition=data FROM @tblCondition WHERE Id=2                  
    SELECT @ColumnName=data FROM @tblCondition  WHERE Id=1                  
    SELECT @Value=data FROM @tblCondition  WHERE Id=3                  
                      
    IF (@SearchText is null)                  
     BEGIN                  
   SET @SearchText='""'                  
     END                  
    IF(@Value IS NULL)                  
     BEGIN                  
   SET @Value='""'                  
     END                  
    ELSE                  
     BEGIN                  
   SET @Value='"'+@value+'"'                  
     END                 
      
            IF @LocationID = 'null'        
                OR @LocationID = '0'        
                OR @LocationID = ''        
                OR @LocationID = '1'        
                 BEGIN        
                     SET @LocationID = NULL;        
                 END;        
             --DECLARE @tmpLocation TABLE(LocationID INT);        
             --IF(@LocationID IS NOT NULL)        
             --    BEGIN        
             --        INSERT INTO @tmpLocation(LocationID)        
             --               SELECT CAST(Data AS INT)        
             --               FROM dbo.Split(@LocationID, ',');        
             --    END;        
        
        
             SELECT COUNT(VGAH.MultipleSelectionID) OVER() TotalCount,        
                    VGAH.MultipleSelectionID,        
                    CASE        
                   WHEN @CompanyID = 1        
                             OR (@CompanyID <> 1        
          AND VGAH.IsVisible = 1)        
                        THEN VGAH.ClientName        
                        ELSE '--'        
                    END ClientName,        
                    ISNULL(VGAH.ClientContactName, '--') AS VendorManager,        
                    ISNULL(VGAH.ContactNumber, '') AS ContactNumber,        
                    VGAH.RequirementCode,        
                    VGAH.RequirementID,        
                    VGAH.JobTitleText,        
        VGAH.CandidateID,        
                    ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), VGAH.Email) AS CandidateName,        
                    VGAH.Email,        
                    VGAH.Home,        
                    VGAH.Mobile,        
                    VGAH.Fax,        
                    VGAH.Work,        
                    VGAH.WorkExt,        
                    VGAH.ActionTakenDate,        
                    SubmittedBy = VGAH.DisplayUserName,        
                    VGAH.ActionName AS CurrentAction,        
                    CTM.CityName+', '+STM.StateShortName AS Location,        
                    VGAH.ClientJobCode,        
                    HiringManagers = STUFF(        
                                          (        
                                              SELECT ', '+CHMM.ClientHiringManagerName        
                                              FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)        
                                                   INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID        
                                              WHERE VGAH.RequirementID = RHMT.RequirementID        
                                              FOR XML PATH('')        
                                          ), 1, 1, ''),        
          HiringManagerLocations = STUFF(        
                                                  (        
                                                      SELECT CASE                                                                   WHEN EXISTS        
                                                      (        
                                                          SELECT 1        
                                                          FROM vw_AddressDetail vw        
                                                          WHERE VW.AddressID = CHMCT.AddressID        
                                                      )        
                                                                 THEN '; '+        
                                                      (        
                                                          SELECT ISNULL(NULLIF(CONCAT(vw.CityName, ' ', NULLIF(CONCAT(vw.StateShortName, ''), '')), ' '), '--')        
                                                          FROM vw_AddressDetail vw with (nolock)        
                                                          WHERE VW.AddressID = CHMCT.AddressID        
                                                      )        
                                                                 ELSE CONCAT('; ', '--')        
                                                             END        
                                                      FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)        
                                                           INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID        
                                                           LEFT JOIN ClientHiringManagerContactTxn CHMCT WITH (NOLOCK) ON CHMM.ClientHiringManagerID = CHMCT.ClientHiringManagerID        
                                                      WHERE VGAH.RequirementID = RHMT.RequirementID        
                                                      FOR XML PATH('')        
                                                  ), 1, 1, ''),        
            HiringManagerDepartments = STUFF        
            (        
                (        
                    SELECT         
                        CASE        
                            WHEN EXISTS        
                            (        
                                SELECT 1        
                                FROM DepartmentMaster DM WITH (NOLOCK)        
                                WHERE DM.DepartmentID = CHMM.DepartmentID        
                            )        
                            THEN '; ' +         
                            (        
                                SELECT DM.DepartmentName        
                                FROM DepartmentMaster DM WITH (NOLOCK)        
                                WHERE DM.DepartmentID = CHMM.DepartmentID        
                            )        
                            ELSE CONCAT('; ', '--')        
                        END        
                    FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)        
                        INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID        
   WHERE VGAH.RequirementID = RHMT.RequirementID        
                    FOR XML PATH('')        
                )        
                , 1, 1, ''        
            ),        
             (        
                 SELECT DisplayUserName        
                 FROM UserMaster WITH (NOLOCK)        
                 WHERE UserID = VGAH.AccountManager        
             ) AS AccountManager,        
    ISNULL(dbo.UDF_GetCandidateSourceName(VGAH.CandidateID),'--') AS SupportProvider,        
    DM.DepartmentName as JobDepartment, VGAH.CandidateCode      
             FROM [VW_GeneralisedAdminHeader] AS VGAH WITH (NOLOCK)        
      INNER JOIN RequirementMaster RM WITH (NOLOCK) ON VGAH.RequirementID = RM.RequirementID                  
    INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID       
       LEFT JOIN MultipleSelection subMS WITH (NOLOCK) ON subMS.SelectionID=VGAH.SelectionID AND subMS.ActionTaken=3        
       INNER JOIN OfferReceivedTXN AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = VGAH.MultipleSelectionID        
                   INNER JOIN OfferReceivedMaster AS OAM WITH (NOLOCK) ON OAM.OfferReceivedID = OAT.OfferReceivedID        
       LEFT JOIN UserMaster ActM WITH (NOLOCK) ON ActM.UserID = VGAH.AccountManager        
       LEFT JOIN AddressMaster ADM WITH (NOLOCK) ON ADM.AddressID = VGAH.AddressID        
                   LEFT JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID = ADM.ZIPCodeID        
                   LEFT JOIN CityMaster CTM WITH (NOLOCK) ON CTM.CityID = ZM.CityID        
                   LEFT JOIN StateMaster STM WITH (NOLOCK) ON STM.StateID = CTM.StateID        
       LEFT JOIN DepartmentMaster DM WITH (NOLOCK) ON DM.DepartmentID= VGAH.DepartmentID        
             WHERE         
    --VGAH.ActionID = 6        
    --               AND        
        VGAH.ActionTaken = 6        
                   AND CAST(VGAH.ACtionTakenDate AS DATE) BETWEEN CAST(ISNULL(@StartDate, VGAH.ACtionTakenDate) AS DATE) AND CAST(ISNULL(@EndDate, VGAH.ACtionTakenDate) AS DATE)
				     AND ((@PfizerID=@ClientID AND VGAH.CompanyID = 14)OR(@PfizerID<>@ClientID AND 1=1))                             
					and  VGAH.ClientID = @ClientID    

       
                       
                   AND (((@RequirementID IS NULL        
                          OR @RequirementID = 0)        
                         AND 1 = 1)        
                        OR ((@RequirementID IS NOT NULL        
                     AND @RequirementID > 0)        
                            AND EXISTS        
                           (        
                               SELECT 1        
                               FROM RequirementAssignTxn RAT WITH (NOLOCK)        
                               WHERE RAT.RequirementID = @RequirementID        
                                     AND rat.RequirementID = VGAH.RequirementID        
                           )))        
                   AND VGAH.StatusID <> 10  
       AND ((@DepartmentID IS NOT NULL AND @DepartmentID > 0 AND VGAH.DepartmentID = @DepartmentID)        
      OR ((@DepartmentID IS NULL OR @DepartmentID = 0) AND 1=1))        
      AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND VGAH.CostCenterNumber = @CostCenterNumber) OR        
       ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))         
       AND ((@LocationID IS NOT NULL        
        AND VGAH.StateID IN (SELECT CAST(Data AS INT) FROM dbo.Split(@LocationID, ','))) OR (@LocationID IS NULL AND 1 = 1))      
   AND ((@SearchText='""' AND 1=1)                  
      OR (@SearchText<>'""' AND Contains(RM.RequirementCode,@SearchText) OR Contains(JTM.JobTitleText,@SearchText)))                  
     --for filtrabl grid option                  
     AND ((@Value='""' AND 1=1)                  
      OR (@Value<>'""' AND @Condition=2 AND @ColumnName='JobTitleText' AND Contains(JTM.JobTitleText,@value))                  
      OR (@Value<>'""' AND @Condition=2 AND @ColumnName='RequirementCode' AND Contains(Rm.RequirementCode ,@value))                  
                        
      OR (@Value<>'""' AND @Condition=1 AND @ColumnName='JobTitleText' AND JTM.JobTitleText=@value)                  
      OR (@Value<>'""' AND @Condition=1 AND @ColumnName='RequirementCode' AND Rm.RequirementCode=@value)                  
                  
      OR (@Value<>'""' AND @Condition=10 AND @ColumnName='JobTitleText' AND JTM.JobTitleText<>@value)                  
      OR (@Value<>'""' AND @Condition=10 AND @ColumnName='RequirementCode' AND Rm.RequirementCode<>@value)                  
      )       
    ORDER BY                   
                CASE                  
      WHEN @OrderBy = 'JobTitleText' AND @SortBy = 0                  
                    THEN VGAH.JobTitleText                  
                END ASC,                  
    CASE                  
                    WHEN @OrderBy = 'JobTitleText' AND @SortBy = 1                  
                    THEN VGAH.JobTitleText                  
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
                    THEN VGAH.RequirementID                  
                END DESC,                  
                CASE                  
                    WHEN @OrderBy = 'RequirementID' AND @SortBy = 0                  
                    THEN VGAH.RequirementID                  
                END DESC,                  
                CASE                  
                    WHEN @OrderBy = 'MultipleSelectionID'                  
                        AND @SortBy = 0                  
                    THEN VGAH.MultipleSelectionID                  
                END ASC,                  
                CASE                  
                    WHEN @OrderBy = 'MultipleSelectionID' AND @SortBy = 1                  
                    THEN VGAH.MultipleSelectionID                  
                END DESC,                  
                CASE                  
                    WHEN @OrderBy = 'SubmittedBy' AND @SortBy = 0                  
                    THEN VGAH.DisplayUserName                  
                END ASC,                  
                CASE                  
                    WHEN @OrderBy = 'SubmittedBy' AND @SortBy = 1                  
                    THEN VGAH.DisplayUserName                  
                END DESC,                  
                CASE                  
                    WHEN @OrderBy = 'ActionTakenDate' AND @SortBy = 0                  
                    THEN VGAH.ActionTakenDate                  
                END ASC,                  
                CASE                  
                    WHEN @OrderBy = 'ActionTakenDate' AND @SortBy = 1                  
                    THEN VGAH.ActionTakenDate                  
                END DESC,                  
                CASE                  
                    WHEN @OrderBy = 'AccountManager' AND @SortBy = 0                  
                    THEN AccountManager                  
       END ASC,                  
                CASE                  
                    WHEN @OrderBy = 'AccountManager' AND @SortBy = 1                  
                    THEN AccountManager                  
                END DESC        
             OFFSET @FIRSTRECORD ROWS        
             FETCH NEXT @PAGESIZE ROWS ONLY OPTION (RECOMPILE);        
        
             SET NOCOUNT OFF;        
         END TRY        
         BEGIN CATCH        
             EXEC uspErrorHandling;        
         END CATCH;        
     END;

GO

