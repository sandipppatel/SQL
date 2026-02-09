
CREATE PROCEDURE [Usp_SC_AdminHeader_TotalOffersCount]       
--===========================================================      
--Author  : Ravisha    
--Updated On : 01 July 2024    
--Description : Get detail of Admin Header...      
--Parameters : Exec [Usp_SC_AdminHeader_TotalOffersCount] 1,NULL,NULL,NULL,1,1095,0,NULL,NULL,NULL, 'JPMC-0001'      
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
    DECLARE  @TotalOffers INT = 0;    
      
    DECLARE @ClientIDs VARCHAR(1000) = NULL, @DeptID INT = 0;    
    
    IF @ClientID > 0    
    BEGIN    
     DECLARE @CID INT = -1    
     --SELECT @CID = ISNULL(SourceProsV15ClientID,-1) FROM SourceAbled.dbo.ClientMappingWithSourceProsV15 WITH(NOLOCK)    
     --WHERE SourceAbledClientID = @ClientID    
    
     select @CID = ISNULL(ClientID,-1) from ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID     
    
     SET @ClientID = @CID    
    
    END    
    ELSE     
    BEGIN    
     SELECT @ClientIDs = STUFF((SELECT ',' + CAST(CMSP.ClientID as VARCHAR)    
          FROM clientAtsTxn CMSP WITH(NOLOCK)    
          INNER JOIN ClientMaster CM WITH(NOLOCK) ON CMSP.ClientID = CM.ClientID    
          GROUP BY CMSP.ClientID    
          FOR XML PATH('')), 1, LEN(','), '')    
    
     --STUFF((SELECT ',' + CAST(SourceProsV15ClientID as VARCHAR)    
     --     FROM [RANGAMGS].SourceAbled.dbo.ClientMappingWithSourceProsV15 CMSP WITH(NOLOCK)    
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
  
        AND ((@DeptID = 0 AND 1=1) OR (@DeptID > 0 AND RM.DepartmentID = @DeptID))    
        AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND RM.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))    
         AND ((@LocationName IS NOT NULL    
        AND EXISTS(Select 1 from @tmpLocation tt Where tt.LocationID = ReqLocation.CityID    
         )) OR (@LocationName IS NULL AND 1 = 1));    
        
    SELECT @TotalOffers AS TotalOffers;    
                       
     SET NOCOUNT OFF;    
         END TRY    
         BEGIN CATCH    
             EXEC uspErrorHandling;    
         END CATCH;    
     END;

GO

