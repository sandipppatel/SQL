
    
    
          
CREATE PROCEDURE[dbo].[Usp_SC_AdminHeader_CurrentOnBoardingList]             
            
/*  
============================================================================================
 Author       : Ravisha  
 Created On   : 17 May 2024  
 Description  : AdminHeader Current Onboarding details.
============================================================================================

 Change History:
 | SrNo | UpdatedDate | UpdatedBy     | Description                                              |
 |------|-------------|---------------|----------------------------------------------------------|
 | 1    | 06/06/2025  | Brijesh       | Pfizer dashboard issue resolved                         |
 | 2    | 06/08/2025  | Haresh Kyada  | Added Pfizer ClientID-based conditional filter logic     |
  Pfizer ClientID Logic:
 1. Retrieve PfizerClientID from AppConfig for CompanyID = 1.
 2. If @ClientID = PfizerClientID, enforce: RM.CompanyID = 14 (Pfizer-specific).
 3. Else (for other clients), allow all (1 = 1).
 4. Ensure RM.ClientID = @ClientID always.
============================================================================================
*/       
--declare         
@PageNo         INT      = 1,            
@PageSize       INT      = 10,            
@StartDate      DATETIME = NULL,            
@EndDate        DATETIME = NULL,            
@LocationID    VARCHAR(1000) = '0',            
@CompanyID      INT      = 0,            
@ClientID       INT      = 0,            
@RequirementID  INT      = 0,            
@DepartmentID  INT      = 0,            
@ActionID       INT      = 0,        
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
            
            
             SELECT ROW_NUMBER() OVER(ORDER BY S.SelectionID) AS RecordNo,            
                    S.SelectionID,            
                    SS.ActionID,            
                    CM.CandidateID,            
                    CM.FirstName,            
                    CM.LastName,    
     CM.FirstName + ' ' + CM.LastName AS CandidateName,  
                    RM.RequirementID,            
                    RM.RequirementCode     ,            
                    --Changes added by Nehal T            
                    JTM.JobTitleText,            
                    AM.DisplayUserName AS 'AccountManager',            
                    CONVERT( VARCHAR(9), RR.PayRateToCandidate) AS 'PayRate',            
                    CONVERT( VARCHAR(9), RR.BillRateFromClient) AS 'BillRate',            
                    CL.ClientName,            
                    CCT.ClientContactName,            
                    OAM.Comment,            
      OAM.OfferAcceptedStartDate,            
                    OAM.OfferAcceptedEndDate,            
                    OAM.OfferAcceptedID,            
                    OAT.OfferAcceptedTXNID,            
                    Cl.ClientAccountTypeID,            
                    COUNT(1) OVER() AS TotalCount,            
                    OfferReceivedStartDate = OAM.CreatedDate,            
                    OBST.OnBoardingStatusID     , --added by nikita --24/6/2016            
                    OnBoardingStatusDate = OBST.ModifiedDate     , --added by nikita --24/6/2016                      
                    CL.BackGroundCheckUrl     , --Nehal T --04/18/2017            
                    CL.DrugTestCheckUrl     , --Nehal T --04/25/2017            
             (            
                 SELECT 1            
                 FROM candidateflag WITH (NOLOCK)            
                 WHERE flagID = 2            
                       AND CandidateID = S.CandidateID            
             ) AS IsSMS     ,            
                   
                    RM.JobTypeID,            
                    RM.ClientJobCode,            
     HiringManagers = STUFF(            
                                          (            
                                              SELECT CONCAT('; ', CHMM.ClientHiringManagerName)            
                                              FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)            
                                                   INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID            
                                              WHERE RM.RequirementID = RHMT.RequirementID            
                                              FOR XML PATH('')            
                                          ), 1, 1, ''),            
                    HiringManagerLocations = STUFF(            
                                                  (            
                                                      SELECT CASE            
                                                                 WHEN EXISTS            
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
                                    WHERE RM.RequirementID = RHMT.RequirementID            
                                                      FOR XML PATH('')            
                                                  ), 1, 1, ''),            
                    HiringManagerDepartments = STUFF(            
                                                    (            
                                                        SELECT CASE            
                                                                   WHEN EXISTS            
                                                        (            
                                                            SELECT 1            
                                                            FROM DepartmentMaster DM WITH (NOLOCK)            
                                                            WHERE DM.DepartmentID = CHMM.DepartmentID            
                                                        )            
                                                                   THEN '; '+            
                                                        (            
                                                            SELECT DM.DepartmentName            
                                                            FROM DepartmentMaster DM WITH (NOLOCK)            
                                                            WHERE DM.DepartmentID = CHMM.DepartmentID            
                                                        )            
                                                                   ELSE CONCAT('; ', '--')            
                                                               END            
                                                        FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)            
                                                             INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID            
                                                        WHERE RM.RequirementID = RHMT.RequirementID            
                                                        FOR XML PATH('')            
                                                    ), 1, 1, ''),            
     ReqLoc.City + ', ' + ReqLoc.StateShortName AS Location,            
      DM.DepartmentName as JobDepartment            
             FROM Selection S WITH (NOLOCK)            
                  INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID            
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID            
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID --Changes added by Nehal T            
                  LEFT OUTER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID            
                  LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID            
                  LEFT OUTER JOIN UserMaster AM WITH (NOLOCK) ON RUT.AccountManager = AM.UserID            
    LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RM.RequirementID = RR.RequirementID            
                  INNER JOIN PayRateTypeMaster PRTM WITH (NOLOCK) ON PRTM.PayRateTypeID = RR.PayRateTypeID --            
                  LEFT JOIN ClientMaster CL WITH (NOLOCK) ON RM.ClientID = CL.ClientID            
                  LEFT OUTER JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID            
                  LEFT OUTER JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID            
                  LEFT JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID            
                  LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID            
                  LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID            
                  LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID            
                  LEFT JOIN OnBoardingStatusTxn OBST WITH (NOLOCK) ON OBST.OfferAcceptedID = OAM.OfferAcceptedID            
                  LEFT JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID              
      LEFT JOIN vw_SC_AdminHeader_RequirementLocation ReqLoc WITH(NOLOCK) ON ReqLoc.RequirementID = RM.RequirementID            
      LEFT JOIN DepartmentMaster DM WITH (NOLOCK) ON DM.DepartmentID= RM.DepartmentID            
   
             WHERE             
   
       MS.ActionTaken = @ActionID            
                  
  AND ((@PfizerID=@ClientID AND RM.CompanyID = 14)OR(@PfizerID<>@ClientID AND 1=1))                             
        and  RM.ClientID = @ClientID                
                   AND (((@RequirementID IS NULL            
                          OR @RequirementID = 0)            
                         AND 1 = 1)            
                        OR ((@RequirementID IS NOT NULL            
                             AND @RequirementID > 0)            
                            AND RM.RequirementID = @RequirementID))            
                   AND RST.StatusID <> 10 AND ((@LocationID IS NOT NULL            
                  AND ReqLoc.StateID IN            
                  (            
     SELECT CAST(Data AS INT)            
                    FROM dbo.Split(@LocationID, ',')            
                  )) OR (@LocationID IS NULL AND 1 = 1)) AND             
       CAST(Ms.ActionTakenDate AS DATE) BETWEEN CAST(ISNULL(@StartDate, Ms.ActionTakenDate) AS DATE) AND CAST(ISNULL(@EndDate, Ms.ActionTakenDate) AS DATE)        
     AND ((@DepartmentID IS NOT NULL AND @DepartmentID > 0 AND RM.DepartmentID = @DepartmentID)              
      OR ((@DepartmentID IS NULL OR @DepartmentID = 0) AND 1=1))        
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
                    THEN RM.RequirementID                    
                END DESC,                    
                CASE                    
                    WHEN @OrderBy = 'RequirementID' AND @SortBy = 0                    
                    THEN RM.RequirementID                    
                END DESC,                    
                CASE                    
                    WHEN @OrderBy = 'MultipleSelectionID'                    
                        AND @SortBy = 0                    
                    THEN MS.MultipleSelectionID                    
                END ASC,                    
                CASE                    
                    WHEN @OrderBy = 'MultipleSelectionID' AND @SortBy = 1                    
                    THEN MS.MultipleSelectionID                    
                END DESC,                    
                CASE                    
                    WHEN @OrderBy = 'SubmittedBy' AND @SortBy = 0                    
                    THEN DisplayUserName                    
                END ASC,                    
                CASE                    
                    WHEN @OrderBy = 'SubmittedBy' AND @SortBy = 1                    
                    THEN DisplayUserName                    
                END DESC,                    
                CASE                    
                    WHEN @OrderBy = 'ActionTakenDate' AND @SortBy = 0                    
                    THEN ActionTakenDate                    
                END ASC,                    
                CASE                    
                    WHEN @OrderBy = 'ActionTakenDate' AND @SortBy = 1                    
                    THEN ActionTakenDate                    
                END DESC,                    
                CASE                    
                    WHEN @OrderBy = 'AccountManager' AND @SortBy = 0                    
                    THEN AccountManager                    
                END ASC,                    
                CASE                    
                    WHEN @OrderBy = 'AccountManager' AND @SortBy = 1                    
                    THEN AccountManager                    
                END DESC          
      OFFSET @firstRecord ROWS FETCH NEXT @PageSize ROWS ONLY              
             OPTION(RECOMPILE);        
              
            
                 SET NOCOUNT OFF;            
         END TRY            
         BEGIN CATCH            
             EXEC uspErrorHandling;            
         END CATCH;            
     END;

GO

