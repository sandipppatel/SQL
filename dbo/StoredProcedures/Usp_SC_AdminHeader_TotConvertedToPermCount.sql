CREATE PROCEDURE [Usp_SC_AdminHeader_TotConvertedToPermCount]       
--===========================================================      
--Author  : Ravisha    
--Updated On : 01 July 2024    
--Description : Get detail of Admin Header.      
--Parameters : Exec [Usp_SC_AdminHeader_TotConvertedToPermCount] 1,NULL,NULL,NULL,1,1095,0,NULL,NULL,NULL, 'JPMC-0001'      
--===========================================================      
@LocationID    VARCHAR(500) = '1',      
@StartDate     DATETIME     = NULL, --'01/01/2021',      
@EndDate       DATETIME     = NULL, --'12/31/2021',      
@CompanyID     INT          = 1,      
@ClientID      INT          = 0,      
@RequirementID INT          = 0,      
@DepartmentName  VARCHAR(100)   = NULL,      
@CostCenterNumber VARCHAR(100) = NULL,      
@LocationName   VARCHAR(1000) = NULL,      
@RequirementCode   VARCHAR(100) = NULL   
AS    
     BEGIN    
         BEGIN TRY    
             SET NOCOUNT ON;    
    DECLARE @Inhouse INT =0    
    DECLARE @InHouseClientID INT=110;    
             --SET @EndDate = DATEADD(ms, 86399997, @EndDate);    
                
       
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
       WHERE CONCAT(LTRIM(RTRIM(CM.CityName)),', ',LTRIM(RTRIM(SM.StateShortName)),' ', LTRIM(RTRIM(COM.CountryShortName))) IN (select replace(Data,'!~!',',') from dbo.split(@LocationName, ',') )    
                 END;    
             ELSE    
                 BEGIN    
                   SET @LocationName  =  null;    
                 END;    
                
             IF @CompanyID = 0    
                OR @CompanyID IS NULL    
                 BEGIN    
                     SET @CompanyID = 1;    
                 END;    
    DECLARE @TotalAssignmentCompletedCount INT= 0;     
    DECLARE @OpenJobCount INT = 0;    
    DECLARE @newReqTotPos INT= 0,     
      @newReqTotHired INT= 0,    
      @newReqTotPositions INT= 0;    
    DECLARE @TotPipelinedJobCount INT = 0,    
      @TotActiveJobCount INT= 0;    
                DECLARE @activeHeadCount INT= 0;    
    DECLARE @TotHired INT = 0,     
            @TotDirectHired INT,     
      @TotContingentHired INT,     
      @TotConvertToPerm INT= 0,    
      @TotConcluded INT = 0,    
      @TotNotHired INT = 0,    
      @TotalSubmissions INT = 0,    
      @TotalInterviews INT = 0,    
      @TotalShortlist INT = 0,    
      @TotalOffers INT = 0;    
    DECLARE @TotalTerminated INT= 0;    
    DECLARE @TotalContractorResignation INT= 0, @ClientIDs VARCHAR(1000) = NULL, @DeptID INT = 0;    
    DECLARE @TotalTransferred INT= 0;    
    
    IF @ClientID > 0    
    BEGIN    
     DECLARE @CID INT = -1    
     --SELECT @CID = ISNULL(SourceProsV15ClientID,-1) FROM TalentArbor.dbo.ClientMappingWithSourceProsV15 WITH(NOLOCK)    
     --WHERE SourceAbledClientID = @ClientID    
    
     select @CID = ISNULL(ClientID,-1) from ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID     
    
     SET @ClientID = @CID    
     IF @CID = @InHouseClientID    
     BEGIN    
      SET @Inhouse = 1    
     END    
    END    
    ELSE     
    BEGIN    
     SELECT @ClientIDs = STUFF((SELECT ',' + CAST(CMSP.ClientID as VARCHAR)    
          FROM clientAtsTxn CMSP WITH(NOLOCK)    
          INNER JOIN ClientMaster CM WITH(NOLOCK) ON CMSP.ClientID = CM.ClientID    
          GROUP BY CMSP.ClientID    
          FOR XML PATH('')), 1, LEN(','), '')    
    
     --STUFF((SELECT ',' + CAST(SourceProsV15ClientID as VARCHAR)    
     --     FROM [RANGAMGS].TalentArbor.dbo.ClientMappingWithSourceProsV15 CMSP WITH(NOLOCK)    
     --     INNER JOIN ClientMaster CM WITH(NOLOCK) ON CMSP.SourceProsV15ClientID = CM.ClientID    
     --     GROUP BY CMSP.SourceProsV15ClientID    
     --     FOR XML PATH(''), TYPE).value('text()[1]','NVARCHAR(max)'), 1, LEN(','), '')    
    END    
    
    IF @DepartmentName IS NOT NULL AND @DepartmentName <> ''    
    BEGIN    
     SET @DeptID = (SELECT DepartmentID FROM DepartmentMaster WITH(NOLOCK) WHERE DepartmentName = @DepartmentName)    
    END    
    
    IF @RequirementCode IS NOT NULL AND @RequirementCode <> ''    
    BEGIN    
     SELECT @RequirementID = RequirementID FROM RequirementMaster WITH(NOLOCK) WHERE RequirementCode = @RequirementCode    
    END    
    
    -- Beginning of Total Assignment Completed Count (i.e. Employees where EPSM.EPSMID = 3 -- Project completed)    
                 
             SELECT @TotalAssignmentCompletedCount = COUNT(SS.CandidateID)    
             FROM EmploymentOfferAcceptedTXN eOTxn WITH (NOLOCK)    
                  INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK) ON oTxn.OfferAcceptedTXNID = eOTxn.OfferAcceptedTXNID    
                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = oTxn.MultipleSelectionID    
                                                                   AND MS.ActionTaken = 7    
                  INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID    
                  INNER JOIN SingleSelection SLS WITH (NOLOCK) ON SLS.SelectionID = SS.SelectionID    
                  INNER JOIN ActionMaster ATM WITH (NOLOCK) ON SLS.ActionID = ATM.ActionID    
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = SS.CandidateID    
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = SS.RequirementID    
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID    
                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID    
                  INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID    
                  INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID    
                  INNER JOIN ClientMaster CLI WITH (NOLOCK) ON CLI.ClientID = RM.ClientID    
                  LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID    
                  LEFT JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID    
                  LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID    
                  LEFT OUTER JOIN UserMaster AM WITH (NOLOCK) ON AM.UserID = RUT.AccountManager    
                  INNER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = eOTxn.EmploymentOATXNID    
                  LEFT OUTER JOIN    
             (    
                 SELECT EmploymentOATXNID,    
                        EmploymentExpectedEndDate AS EEDate,    
                        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank    
                 FROM EmploymentEnd WITH (NOLOCK)    
             ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID    
                          AND enddate.destrank = 1    
                  INNER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = eOTxn.EmploymentOATXNID    
                  LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) ON EmS.EmploymentProjectStatusMasterID = EPSD.EmploymentProjectStatusMasterID    
                  LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID    
            LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID    
             WHERE EPSD.EmploymentProjectStatusMasterID IN(3)    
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
                  AND (((@RequirementID IS NULL    
                         OR @RequirementID = 0)    
                        AND 1 = 1)    
                       OR ((@RequirementID IS NOT NULL    
                            AND @RequirementID > 0)    
                           AND RM.RequirementID = @RequirementID))    
                  AND RST.StatusID <> 10    
      AND  ((@Inhouse>0 AND 1=1)    
        OR( @Inhouse=0 AND     
        RM.ClientID<>@InHouseClientID ))    
        AND ((@DeptID = 0 AND 1=1) OR (@DeptID > 0 AND RM.DepartmentID = @DeptID))    
        AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND RM.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))    
         AND ((@LocationName IS NOT NULL    
        AND EXISTS(Select 1 from @tmpLocation tt Where tt.LocationID = ReqLocation.CityID    
         )) OR (@LocationName IS NULL AND 1 = 1))    
       AND ((@Inhouse>0 AND 1=1)    
        OR( @Inhouse=0 AND     
        (RM.ClientID<>@InHouseClientID)));    
               
             -- End of Total Assignment Completed Count    
     --Datewise Jobs Count    
             SELECT @OpenJobCount = COUNT(distinct RM.RequirementID)    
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
     AND  ((@Inhouse>0 AND 1=1)    
        OR( @Inhouse=0 AND     
        RM.ClientID<>@InHouseClientID ))    
        AND ((@DeptID = 0 AND 1=1) OR (@DeptID > 0 AND RM.DepartmentID = @DeptID))    
        AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND RM.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))    
         AND ((@LocationName IS NOT NULL    
        AND EXISTS(Select 1 from @tmpLocation tt Where tt.LocationID = ReqLocation.CityID    
         )) OR (@LocationName IS NULL AND 1 = 1))    
       AND (((@RequirementID IS NULL    
                         OR @RequirementID = 0)    
                        AND 1 = 1)    
                       OR ((@RequirementID IS NOT NULL    
                            AND @RequirementID > 0)    
                           AND RM.RequirementID = @RequirementID));    
    
              --Without Date Position count                 
             SELECT @newReqTotPos = ISNULL(SUM(PositionsOpened), 0)    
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
     AND  ((@Inhouse>0 AND 1=1)    
        OR( @Inhouse=0 AND     
        RM.ClientID<>@InHouseClientID ))    
        AND ((@DeptID = 0 AND 1=1) OR (@DeptID > 0 AND RM.DepartmentID = @DeptID))    
        AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND RM.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))    
         AND ((@LocationName IS NOT NULL    
        AND EXISTS(Select 1 from @tmpLocation tt Where tt.LocationID = ReqLocation.CityID    
         )) OR (@LocationName IS NULL AND 1 = 1))    
       AND (((@RequirementID IS NULL    
                         OR @RequirementID = 0)    
                        AND 1 = 1)    
                       OR ((@RequirementID IS NOT NULL    
                            AND @RequirementID > 0)    
                           AND RM.RequirementID = @RequirementID));    
               
             --Without Date Hired count on open requirement                 
             SELECT @newReqTotHired = COUNT(0)    
             FROM dbo.Selection AS S WITH (NOLOCK)    
                  INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
                  INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
                  INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID    
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID    
                                                                       AND RST.StatusID = 1    
                  INNER JOIN RequirementDates RD WITH (NOLOCK) ON RM.RequirementID = RD.RequirementID    
                  INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID    
                  INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID    
                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID    
                  INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID    
                  LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
                  LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
                  LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID    
                  LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID    
             WHERE SS.ActionID = 7    
                   AND Ms.actionTaken = 7    
                   AND OAM.HiringStatusID = 2    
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
     AND  ((@Inhouse>0 AND 1=1)    
        OR( @Inhouse=0 AND     
        RM.ClientID<>@InHouseClientID ))    
        AND ((@DeptID = 0 AND 1=1) OR (@DeptID > 0 AND RM.DepartmentID = @DeptID))    
        AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND RM.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))    
         AND ((@LocationName IS NOT NULL    
        AND EXISTS(Select 1 from @tmpLocation tt Where tt.LocationID = ReqLocation.CityID    
         )) OR (@LocationName IS NULL AND 1 = 1))    
       AND (((@RequirementID IS NULL    
                         OR @RequirementID = 0)    
                        AND 1 = 1)    
                       OR ((@RequirementID IS NOT NULL    
                            AND @RequirementID > 0)    
                           AND RM.RequirementID = @RequirementID));    
                 
    
             SET @newReqTotPositions = @newReqTotPos - @newReqTotHired;    
        
     SELECT @TotPipelinedJobCount = COUNT(RM.RequirementID)    
             FROM dbo.RequirementMaster RM WITH (NOLOCK)    
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID    
                                                                       AND RST.StatusID = 10    
                  LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID    
                  LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID    
             WHERE((RM.CompanyID = @CompanyID))    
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
     AND  ((@Inhouse>0 AND 1=1)    
        OR( @Inhouse=0 AND     
        RM.ClientID<>@InHouseClientID ))    
        AND ((@DeptID = 0 AND 1=1) OR (@DeptID > 0 AND RM.DepartmentID = @DeptID))    
        AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND RM.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))    
         AND ((@LocationName IS NOT NULL    
        AND EXISTS(Select 1 from @tmpLocation tt Where tt.LocationID = ReqLocation.CityID    
         )) OR (@LocationName IS NULL AND 1 = 1))    
       AND (((@RequirementID IS NULL    
                         OR @RequirementID = 0)    
                        AND 1 = 1)    
                       OR ((@RequirementID IS NOT NULL    
                            AND @RequirementID > 0)    
                           AND RM.RequirementID = @RequirementID));    
    
     SELECT @TotActiveJobCount = COUNT(distinct RM.RequirementID)    
             FROM dbo.RequirementMaster RM WITH (NOLOCK)                      
      INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID    
      LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID    
                  LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID    
                            WHERE      
                            RST.StatusID IN (1, 10) AND    
             ((RM.CompanyID = @CompanyID))    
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
     AND  ((@Inhouse>0 AND 1=1)    
        OR( @Inhouse=0 AND     
        RM.ClientID<>@InHouseClientID ))    
        AND ((@DeptID = 0 AND 1=1) OR (@DeptID > 0 AND RM.DepartmentID = @DeptID))    
        AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND RM.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))    
         AND ((@LocationName IS NOT NULL    
        AND EXISTS(Select 1 from @tmpLocation tt Where tt.LocationID = ReqLocation.CityID    
         )) OR (@LocationName IS NULL AND 1 = 1))    
       AND (((@RequirementID IS NULL    
                         OR @RequirementID = 0)    
                        AND 1 = 1)    
                       OR ((@RequirementID IS NOT NULL    
                            AND @RequirementID > 0)    
                           AND RM.RequirementID = @RequirementID));    
              
    --Active Head Count                
             SELECT @activeHeadCount = COUNT(S.SelectionID)    
             FROM Selection S WITH (NOLOCK)    
                  INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID    
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID    
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID    
                  INNER JOIN ClientMaster CL WITH (NOLOCK) ON RM.ClientID = CL.ClientID    
                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID    
                  INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID    
                  INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID    
                  LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH (NOLOCK) ON EOTxn.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID    
                  INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID    
                  LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID    
                  LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK) ON CCTX.CandidateID = CM.CandidateID --Change made by Nehal    
                  LEFT OUTER JOIN Employment E WITH (NOLOCK) ON EOTxn.EmploymentOATXNID = E.EmploymentOATXNID    
                  LEFT OUTER JOIN    
             (    
                 SELECT EmploymentOATXNID,    
                        EmploymentExpectedEndDate AS EEDate,    
                        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank    
                 FROM EmploymentEnd    
             ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID    
                          AND enddate.destrank = 1    
                  LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID    
                  LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID    
             WHERE SS.ActionID = 7    
                   AND MS.ActionTaken = 7    
                   AND OAM.HiringStatusID = 2    
                   AND EPSD.EmploymentProjectStatusMasterID IN(1, 10, 11)    
        AND (((@ClientID IS NULL    
                         OR (@ClientID = 0))    
                        AND (@ClientIDs IS NOT NULL AND @ClientIDs <> '' AND CL.ClientID IN    
       (    
        SELECT Data    
        FROM dbo.Split(@ClientIDs, ',')    
       )))    
                       OR ((@ClientID IS NOT NULL    
                            AND @ClientID > 0 AND @ClientID <> 110)    
                           AND CL.ClientID = @ClientID))  -- AND (OAM.OfferAcceptedEndDate >= GETDATE() OR OAM.OfferAcceptedEndDate IS NULL )    
     AND  ((@Inhouse>0 AND 1=1)    
        OR( @Inhouse=0 AND     
        RM.ClientID<>@InHouseClientID ))    
        AND ((@DeptID = 0 AND 1=1) OR (@DeptID > 0 AND RM.DepartmentID = @DeptID))    
        AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND RM.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))    
         AND ((@LocationName IS NOT NULL    
        AND EXISTS(Select 1 from @tmpLocation tt Where tt.LocationID = ReqLocation.CityID    
         )) OR (@LocationName IS NULL AND 1 = 1))    
       AND (((@RequirementID IS NULL    
                         OR @RequirementID = 0)    
                        AND 1 = 1)    
                       OR ((@RequirementID IS NOT NULL    
                            AND @RequirementID > 0)    
                           AND RM.RequirementID = @RequirementID));    
    
    --Total Hired Count    
             SELECT @TotHired = COUNT(0)    
             FROM dbo.Selection AS S WITH (NOLOCK)    
                  INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
                  INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
                  INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID    
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID    
                  INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID    
                  INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID    
                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID    
                  INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID    
                  LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
                  LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
                  LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID    
                  LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID    
             WHERE SS.ActionID = 7    
                   AND Ms.actionTaken = 7    
                   AND OAM.HiringStatusID = 2    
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
                   AND (((@RequirementID IS NULL    
                          OR @RequirementID = 0)    
                         AND 1 = 1)    
                        OR ((@RequirementID IS NOT NULL    
                             AND @RequirementID > 0)    
                            AND RM.RequirementID = @RequirementID))    
                   AND RST.StatusID <> 10    
       AND  ((@Inhouse>0 AND 1=1)    
        OR( @Inhouse=0 AND     
        RM.ClientID<>@InHouseClientID ))    
        AND ((@DeptID = 0 AND 1=1) OR (@DeptID > 0 AND RM.DepartmentID = @DeptID))    
        AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND RM.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))    
         AND ((@LocationName IS NOT NULL    
        AND EXISTS(Select 1 from @tmpLocation tt Where tt.LocationID = ReqLocation.CityID    
         )) OR (@LocationName IS NULL AND 1 = 1));    
          
             --Total Contingent Hired Count    
             SELECT @TotContingentHired = COUNT(0)    
             FROM dbo.Selection AS S WITH (NOLOCK)    
                  INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
                  INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
                  INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID    
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID    
                 INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID    
                  INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID    
                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID    
                  INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID    
                  LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
                  LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
                  LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID    
                  LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID    
             WHERE SS.ActionID = 7    
                   -- AND OAM.ContractTypeID NOT IN(7)    
                   AND EPSD.EmploymentProjectStatusMasterID IN(1)    
                  AND Ms.actionTaken = 7    
                  AND OAM.HiringStatusID = 2    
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
                  AND (((@RequirementID IS NULL    
                         OR @RequirementID = 0)    
                        AND 1 = 1)    
                       OR ((@RequirementID IS NOT NULL    
                            AND @RequirementID > 0)    
                           AND RM.RequirementID = @RequirementID))    
                  AND RST.StatusID <> 10    
      AND  ((@Inhouse>0 AND 1=1)    
        OR( @Inhouse=0 AND     
        RM.ClientID<>@InHouseClientID ))    
        AND ((@DeptID = 0 AND 1=1) OR (@DeptID > 0 AND RM.DepartmentID = @DeptID))    
        AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND RM.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))    
         AND ((@LocationName IS NOT NULL    
        AND EXISTS(Select 1 from @tmpLocation tt Where tt.LocationID = ReqLocation.CityID    
         )) OR (@LocationName IS NULL AND 1 = 1));    
                 
                 
             --Total Direct Hired Count    
             SELECT @TotDirectHired = COUNT(0)    
             FROM dbo.Selection AS S WITH (NOLOCK)    
                  INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
                  INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
                  INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID    
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID    
                  INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID    
                  INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID    
                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID    
                  INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID    
                  LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
                  LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
                  LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID    
                  LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID    
             WHERE SS.ActionID = 7    
                   AND OAM.ContractTypeID = 7    
                   AND Ms.actionTaken = 7    
                   AND EPSD.EmploymentProjectStatusMasterID IN(11)    
                  AND OAM.HiringStatusID = 2    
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
                  AND (((@RequirementID IS NULL    
                         OR @RequirementID = 0)    
                        AND 1 = 1)    
                       OR ((@RequirementID IS NOT NULL    
                            AND @RequirementID > 0)    
                           AND RM.RequirementID = @RequirementID))    
                  AND RST.StatusID <> 10    
      AND  ((@Inhouse>0 AND 1=1)    
        OR( @Inhouse=0 AND     
        RM.ClientID<>@InHouseClientID ))    
        AND ((@DeptID = 0 AND 1=1) OR (@DeptID > 0 AND RM.DepartmentID = @DeptID))    
        AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND RM.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))    
         AND ((@LocationName IS NOT NULL    
        AND EXISTS(Select 1 from @tmpLocation tt Where tt.LocationID = ReqLocation.CityID    
         )) OR (@LocationName IS NULL AND 1 = 1));    
                 
     --Total Concluded Candidates Count    
             SELECT @TotConcluded = COUNT(1)    
             FROM EmploymentOfferAcceptedTXN eOTxn WITH (NOLOCK)    
                  INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK) ON oTxn.OfferAcceptedTXNID = eOTxn.OfferAcceptedTXNID    
                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = oTxn.MultipleSelectionID    
                                                                   AND MS.ActionTaken = 7    
                  INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID    
                  INNER JOIN SingleSelection SLS WITH (NOLOCK) ON SLS.SelectionID = SS.SelectionID    
                  INNER JOIN ActionMaster ATM WITH (NOLOCK) ON SLS.ActionID = ATM.ActionID    
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = SS.CandidateID    
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = SS.RequirementID    
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID    
                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID    
                  INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID    
                  INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID    
                  INNER JOIN ClientMaster CLI WITH (NOLOCK) ON CLI.ClientID = RM.ClientID    
         LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID    
                  LEFT JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID    
                  LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID    
                  LEFT OUTER JOIN UserMaster AM WITH (NOLOCK) ON AM.UserID = RUT.AccountManager    
                  INNER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = eOTxn.EmploymentOATXNID    
                  LEFT OUTER JOIN    
             (    
                 SELECT EmploymentOATXNID,    
                        EmploymentExpectedEndDate AS EEDate,    
                        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank    
     FROM EmploymentEnd WITH (NOLOCK)    
             ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID    
                          AND enddate.destrank = 1    
                  INNER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = eOTxn.EmploymentOATXNID    
                  LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) ON EmS.EmploymentProjectStatusMasterID = EPSD.EmploymentProjectStatusMasterID    
                  LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID    
                  LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID    
             WHERE --EPSD.EmploymentProjectStatusMasterID NOT IN(1, 9, 11, 12)    
      EPSD.EmploymentProjectStatusMasterID NOT IN(1, 9)    
                  AND RST.StatusID <> 10    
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
     AND  ((@Inhouse>0 AND 1=1)    
        OR( @Inhouse=0 AND     
        RM.ClientID<>@InHouseClientID ))    
        AND ((@DeptID = 0 AND 1=1) OR (@DeptID > 0 AND RM.DepartmentID = @DeptID))    
        AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND RM.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))    
         AND ((@LocationName IS NOT NULL    
        AND EXISTS(Select 1 from @tmpLocation tt Where tt.LocationID = ReqLocation.CityID    
         )) OR (@LocationName IS NULL AND 1 = 1))    
       AND (((@RequirementID IS NULL    
                         OR @RequirementID = 0)    
                        AND 1 = 1)    
                       OR ((@RequirementID IS NOT NULL    
                            AND @RequirementID > 0)    
                           AND RM.RequirementID = @RequirementID));    
                 
     --Total Converted To Perm    
             SELECT @TotConvertToPerm = COUNT(0)    
             FROM dbo.Selection AS S WITH (NOLOCK)    
                  INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
                  INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
                  INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID    
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID    
                  INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID    
                  INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID    
                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID    
        INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID    
                  LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
                  LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
                  LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID    
                  LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID    
             WHERE SS.ActionID = 7    
                   --AND OAM.ContractTypeID NOT IN(1)    
                   AND EPSD.EmploymentProjectStatusMasterID = 9    
                   AND Ms.actionTaken = 7    
                   AND OAM.HiringStatusID = 2    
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
                   AND (((@RequirementID IS NULL    
                          OR @RequirementID = 0)    
                         AND 1 = 1)    
                        OR ((@RequirementID IS NOT NULL    
                             AND @RequirementID > 0)    
                            AND RM.RequirementID = @RequirementID))    
                   AND RST.StatusID <> 10    
       AND  ((@Inhouse>0 AND 1=1)    
        OR( @Inhouse=0 AND     
        RM.ClientID<>@InHouseClientID ))    
        AND ((@DeptID = 0 AND 1=1) OR (@DeptID > 0 AND RM.DepartmentID = @DeptID))    
        AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND RM.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))    
         AND ((@LocationName IS NOT NULL    
        AND EXISTS(Select 1 from @tmpLocation tt Where tt.LocationID = ReqLocation.CityID    
         )) OR (@LocationName IS NULL AND 1 = 1));    
                 
    
             --Total Rejected Candidate Count    
             SELECT @TotNotHired = COUNT(1)    
             FROM dbo.Selection AS S WITH (NOLOCK)    
                  INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
                  INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
                  INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID    
                  INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID    
                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID    
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID    
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID    
                  LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID    
                  LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID    
             WHERE SS.ActionID = 7    
                   AND Ms.actionTaken = 7    
                   AND OAM.HiringStatusID = 3    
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
                   AND (((@RequirementID IS NULL    
                          OR @RequirementID = 0)    
                         AND 1 = 1)    
                        OR ((@RequirementID IS NOT NULL    
                             AND @RequirementID > 0)    
                            AND RM.RequirementID = @RequirementID))    
                   AND RST.StatusID <> 10    
       AND  ((@Inhouse>0 AND 1=1)    
        OR( @Inhouse=0 AND     
        RM.ClientID<>@InHouseClientID ))    
        AND ((@DeptID = 0 AND 1=1) OR (@DeptID > 0 AND RM.DepartmentID = @DeptID))    
        AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND RM.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))    
        AND ((@LocationName IS NOT NULL    
        AND EXISTS(Select 1 from @tmpLocation tt Where tt.LocationID = ReqLocation.CityID    
         )) OR (@LocationName IS NULL AND 1 = 1));    
                 
    -- Total Terminated    
               
             SELECT @TotalTerminated = COUNT(1)    
             FROM EmploymentOfferAcceptedTXN eOTxn WITH (NOLOCK)    
                  INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK) ON oTxn.OfferAcceptedTXNID = eOTxn.OfferAcceptedTXNID    
                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = oTxn.MultipleSelectionID    
                                                                   AND MS.ActionTaken = 7    
                  INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID    
                  INNER JOIN SingleSelection SLS WITH (NOLOCK) ON SLS.SelectionID = SS.SelectionID    
                  INNER JOIN ActionMaster ATM WITH (NOLOCK) ON SLS.ActionID = ATM.ActionID    
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = SS.CandidateID    
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = SS.RequirementID    
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID    
                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID    
                  INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID    
                  INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID    
                  INNER JOIN ClientMaster CLI WITH (NOLOCK) ON CLI.ClientID = RM.ClientID    
                  LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID    
                  LEFT JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID    
                  LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID    
                  LEFT OUTER JOIN UserMaster AM WITH (NOLOCK) ON AM.UserID = RUT.AccountManager    
                  INNER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = eOTxn.EmploymentOATXNID    
                  LEFT OUTER JOIN    
             (    
                 SELECT EmploymentOATXNID,    
                        EmploymentExpectedEndDate AS EEDate,    
                        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank    
                 FROM EmploymentEnd WITH (NOLOCK)    
             ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID    
                          AND enddate.destrank = 1    
                  INNER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = eOTxn.EmploymentOATXNID    
                  LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) ON EmS.EmploymentProjectStatusMasterID = EPSD.EmploymentProjectStatusMasterID    
                  LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID    
              LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID    
             WHERE EPSD.EmploymentProjectStatusMasterID IN(8)    
                  AND RST.StatusID <> 10    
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
      AND  ((@Inhouse>0 AND 1=1)    
        OR( @Inhouse=0 AND     
        RM.ClientID<>@InHouseClientID ))    
        AND ((@DeptID = 0 AND 1=1) OR (@DeptID > 0 AND RM.DepartmentID = @DeptID))    
        AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND RM.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))    
         AND ((@LocationName IS NOT NULL    
        AND EXISTS(Select 1 from @tmpLocation tt Where tt.LocationID = ReqLocation.CityID    
         )) OR (@LocationName IS NULL AND 1 = 1))    
       AND (((@RequirementID IS NULL    
                         OR @RequirementID = 0)    
                        AND 1 = 1)    
                       OR ((@RequirementID IS NOT NULL    
                            AND @RequirementID > 0)    
                           AND RM.RequirementID = @RequirementID));    
             
                 
             -- Total Contractor Resignation Candidates    
                
             SELECT @TotalContractorResignation = COUNT(1)    
             FROM EmploymentOfferAcceptedTXN eOTxn WITH (NOLOCK)    
                  INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK) ON oTxn.OfferAcceptedTXNID = eOTxn.OfferAcceptedTXNID    
                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = oTxn.MultipleSelectionID    
                                                                   AND MS.ActionTaken = 7    
                  INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID    
                  INNER JOIN SingleSelection SLS WITH (NOLOCK) ON SLS.SelectionID = SS.SelectionID    
                  INNER JOIN ActionMaster ATM WITH (NOLOCK) ON SLS.ActionID = ATM.ActionID    
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = SS.CandidateID    
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = SS.RequirementID    
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID    
                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID    
                  INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID    
                  INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID    
                  INNER JOIN ClientMaster CLI WITH (NOLOCK) ON CLI.ClientID = RM.ClientID    
                  LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID    
                  LEFT JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID    
                  LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID    
                  LEFT OUTER JOIN UserMaster AM WITH (NOLOCK) ON AM.UserID = RUT.AccountManager    
                  INNER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = eOTxn.EmploymentOATXNID    
                  LEFT OUTER JOIN    
             (    
                 SELECT EmploymentOATXNID,    
                        EmploymentExpectedEndDate AS EEDate,    
                        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank    
          FROM EmploymentEnd WITH (NOLOCK)    
             ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID    
                          AND enddate.destrank = 1    
                  INNER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = eOTxn.EmploymentOATXNID    
                  LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) ON EmS.EmploymentProjectStatusMasterID = EPSD.EmploymentProjectStatusMasterID    
                  LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID    
                  LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID    
             WHERE EPSD.EmploymentProjectStatusMasterID IN(6)    
                  AND RST.StatusID <> 10    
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
      AND  ((@Inhouse>0 AND 1=1)    
        OR( @Inhouse=0 AND     
        RM.ClientID<>@InHouseClientID ))    
        AND ((@DeptID = 0 AND 1=1) OR (@DeptID > 0 AND RM.DepartmentID = @DeptID))    
        AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND RM.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))    
         AND ((@LocationName IS NOT NULL    
        AND EXISTS(Select 1 from @tmpLocation tt Where tt.LocationID = ReqLocation.CityID    
         )) OR (@LocationName IS NULL AND 1 = 1))    
       AND (((@RequirementID IS NULL    
                         OR @RequirementID = 0)    
                        AND 1 = 1)    
                       OR ((@RequirementID IS NOT NULL    
                            AND @RequirementID > 0)    
                           AND RM.RequirementID = @RequirementID));    
    
    --Total Submission Count          
             SELECT @TotalSubmissions = COUNT(DISTINCT MS.MultipleSelectionID)    
             FROM dbo.Selection AS S WITH (NOLOCK)    
                  INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
                  INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
                  INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID    
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID    
                  INNER JOIN dbo.SubmissionTxn AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID    
                  INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID    
                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID    
                  LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID    
                  LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID    
             WHERE SS.ActionID = 3    
                   AND Ms.actionTaken = 3    
                   AND SM.SubmissionStatus = 2    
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
                   AND (((@RequirementID IS NULL    
                          OR @RequirementID = 0)    
                         AND 1 = 1)    
                        OR ((@RequirementID IS NOT NULL    
                             AND @RequirementID > 0)    
                            AND RM.RequirementID = @RequirementID))    
                   AND RST.StatusID <> 10    
       AND  ((@Inhouse>0 AND 1=1)    
        OR( @Inhouse=0 AND     
        RM.ClientID<>@InHouseClientID ))    
        AND ((@DeptID = 0 AND 1=1) OR (@DeptID > 0 AND RM.DepartmentID = @DeptID))    
        AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND RM.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))    
         AND ((@LocationName IS NOT NULL    
        AND EXISTS(Select 1 from @tmpLocation tt Where tt.LocationID = ReqLocation.CityID    
         )) OR (@LocationName IS NULL AND 1 = 1));    
    
    --Total Shortlist Count          
             SELECT @TotalShortlist = COUNT(distinct MS.MultipleSelectionID)    
             FROM dbo.Selection AS S WITH (NOLOCK)    
                  INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
                  INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
                  INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID    
                INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID    
                  INNER JOIN dbo.ShortlistedMaster AS SM WITH (NOLOCK) ON SM.MultipleSelectionID = MS.MultipleSelectionID    
                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID    
                  LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID    
                  LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID    
             WHERE SS.ActionID = 4    
                   AND Ms.actionTaken = 4    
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
                   AND (((@RequirementID IS NULL    
                          OR @RequirementID = 0)    
                         AND 1 = 1)    
                        OR ((@RequirementID IS NOT NULL    
                             AND @RequirementID > 0)    
                            AND RM.RequirementID = @RequirementID))    
                   AND RST.StatusID <> 10    
       AND  ((@Inhouse>0 AND 1=1)    
        OR( @Inhouse=0 AND     
        RM.ClientID<>@InHouseClientID ))    
        AND ((@DeptID = 0 AND 1=1) OR (@DeptID > 0 AND RM.DepartmentID = @DeptID))    
        AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND RM.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))    
         AND ((@LocationName IS NOT NULL    
        AND EXISTS(Select 1 from @tmpLocation tt Where tt.LocationID = ReqLocation.CityID    
         )) OR (@LocationName IS NULL AND 1 = 1));    
                 
    --Total Interview Count          
             SELECT @TotalInterviews = COUNT(0)    
             FROM dbo.Selection AS S WITH (NOLOCK)    
                  INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
                  INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
                  INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID    
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID    
                  INNER JOIN dbo.InterviewTxn AS IT WITH (NOLOCK) ON IT.MultipleSelectionID = MS.MultipleSelectionID    
                  INNER JOIN dbo.InterviewMaster AS IM WITH (NOLOCK) ON IM.InterviewID = IT.InterviewID    
                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID    
                  LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID    
                  LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID    
             WHERE SS.ActionID = 5    
                   AND Ms.actionTaken = 5    
                   --AND IM.InterviewResultID IN (3)    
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
                   AND (((@RequirementID IS NULL    
                          OR @RequirementID = 0)    
                         AND 1 = 1)    
                        OR ((@RequirementID IS NOT NULL    
                             AND @RequirementID > 0)    
                            AND RM.RequirementID = @RequirementID))    
                   AND RST.StatusID <> 10    
       AND  ((@Inhouse>0 AND 1=1)    
        OR( @Inhouse=0 AND     
        RM.ClientID<>@InHouseClientID ))    
        AND ((@DeptID = 0 AND 1=1) OR (@DeptID > 0 AND RM.DepartmentID = @DeptID))    
        AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND RM.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))    
         AND ((@LocationName IS NOT NULL    
        AND EXISTS(Select 1 from @tmpLocation tt Where tt.LocationID = ReqLocation.CityID    
         )) OR (@LocationName IS NULL AND 1 = 1));    
                 
    --Total Offer Count          
             SELECT @TotalOffers = COUNT(0)    
             FROM dbo.Selection AS S WITH (NOLOCK)    
                  INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
                  INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
                  INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID    
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID    
                  INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID    
                  INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID    
                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID    
                  LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID    
                  LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID    
      INNER JOIN EmploymentOfferAcceptedTXN eOTxn WITH (NOLOCK) ON OAT.OfferAcceptedTXNID = eOTxn.OfferAcceptedTXNID    
      INNER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = eOTxn.EmploymentOATXNID    
      LEFT OUTER JOIN Employment E WITH (NOLOCK) ON eOTxn.EmploymentOATXNID = E.EmploymentOATXNID    
      INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID    
      LEFT OUTER JOIN    
      (    
          SELECT EmploymentOATXNID,    
                 EmploymentExpectedEndDate AS EEDate,    
                 ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank    
          FROM EmploymentEnd WITH (NOLOCK)    
      ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID    
                          AND enddate.destrank = 1    
             WHERE SS.ActionID = 7    
                   AND Ms.actionTaken = 7    
                   --AND OAM.HiringStatusID IN (2)    
       --AND EPSD.EmploymentProjectStatusMasterID IN (1)    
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
                   AND (((@RequirementID IS NULL    
                          OR @RequirementID = 0)    
                         AND 1 = 1)    
                        OR ((@RequirementID IS NOT NULL    
                             AND @RequirementID > 0)    
                            AND RM.RequirementID = @RequirementID))    
                   AND RST.StatusID <> 10    
       AND  ((@Inhouse>0 AND 1=1)    
        OR( @Inhouse=0 AND     
        RM.ClientID<>@InHouseClientID ))    
        AND ((@DeptID = 0 AND 1=1) OR (@DeptID > 0 AND RM.DepartmentID = @DeptID))    
        AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND RM.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))    
         AND ((@LocationName IS NOT NULL    
        AND EXISTS(Select 1 from @tmpLocation tt Where tt.LocationID = ReqLocation.CityID    
         )) OR (@LocationName IS NULL AND 1 = 1));    
        
    SELECT     @TotalAssignmentCompletedCount AS TotalAssignmentCompletedCount,    
      @OpenJobCount AS TotOpenJobCount,    
      @newReqTotPositions AS TotalNewPositions,    
      @TotPipelinedJobCount AS TotPipelinedJobCount,    
      @TotActiveJobCount AS TotActiveJobCount,    
      @activeHeadCount AS ActiveHeadCount,    
      @TotHired AS TotHired,    
      @TotContingentHired AS TotContingentHired,    
      @TotDirectHired AS TotDirectHired,    
      @TotConcluded AS TotConcluded,    
      @TotConvertToPerm AS TotConvertedToPerm,    
      @TotalTerminated AS TotalTerminated,    
      @TotalContractorResignation AS TotalContractorResignation,    
      @TotNotHired AS TotNotHired,    
      @TotalSubmissions AS TotalSubmissions,    
      @TotalShortlist AS TotalShortlist,    
      @TotalInterviews AS TotalInterviews,    
      @TotalOffers AS TotalOffers,    
      @TotalTransferred AS TotalTransferred;    
          
       
         
                        
     SET NOCOUNT OFF;    
         END TRY    
         BEGIN CATCH    
             EXEC uspErrorHandling;    
         END CATCH;    
     END;

GO

