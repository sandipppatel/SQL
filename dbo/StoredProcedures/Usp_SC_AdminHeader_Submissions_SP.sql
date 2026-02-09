
   
CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_Submissions_SP]    
/*    
--===========================================================  
--Author  : Ravisha    
--Updated On : 01 July 2024    
--Description : Get detail of Admin Header.      
--Parameters : Exec [Usp_SC_AdminHeader_Submissions_SP] 1,NULL,NULL,NULL,1,1095,0,NULL,NULL,NULL, 'JPMC-0001'      
--===========================================================    
Srno.		UpdateBy				UpdateOn			Comment
1.			Brijesh					26-Jun-2025			Count mis match issue for pfizer - resolved
*/    
 -- Add the parameters for the stored procedure here 
 --declare
@PageNo         INT      = 1,    
@PageSize       INT      = 10,    
@ActionID       INT      = 3,    
@StartDate      DATETIME = NULL,    
@EndDate        DATETIME = NULL,    
@LocationID     VARCHAR(100)      = null,    
@CompanyID      INT      = 0,    
@ClientID       INT      = 0,    
@RequirementID  INT      = 0,    
@DepartmentID  INT   = 0,    
@CostCenterNumber VARCHAR(100) = NULL,    
@LocationName   VARCHAR(1000) = NULL,    
@RequirementCode   VARCHAR(100) = NULL,  
@SearchText VARCHAR(150)='""' ,             
@FilterText VARCHAR(250)=NULL  ,  
@OrderBy       VARCHAR(50) = 'MultipleSelectionID',              
@SortBy        BIT  = 0  
AS    
 BEGIN    
         BEGIN TRY    
             SET NOCOUNT ON;    
               IF @PageSize IS NULL    
                 BEGIN    
                     SET @PageSize = 50;    
                 END;    
             DECLARE @firstRecord INT;    
             SET @firstRecord = (@pageNo - 1) * @pageSize;    
             IF @LocationID = 'null'    
                OR @LocationID = '0'    
                OR @LocationID = ''    
                OR @LocationID = '1'    
                 BEGIN    
                     SET @LocationID = NULL;    
                 END;    
    set @CompanyID = 1;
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
  
    DECLARE @ClientIDs VARCHAR(1000) = NULL, @CID INT = 0    
     
    IF @ClientID > 0    
    BEGIN         
     select @CID = ISNULL(ClientID,-1) from ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID    
    END    
    ELSE     
    BEGIN    
     SELECT @ClientIDs = STUFF((SELECT ',' + CAST(CMSP.ClientID as VARCHAR)    
          FROM clientAtsTxn CMSP WITH(NOLOCK)    
          INNER JOIN ClientMaster CM WITH(NOLOCK) ON CMSP.ClientID = CM.ClientID    
          GROUP BY CMSP.ClientID    
          FOR XML PATH(''), TYPE).value('text()[1]','NVARCHAR(max)'), 1, LEN(','), '')    
    END    
      
    IF @RequirementCode IS NOT NULL AND @RequirementCode <> ''    
    BEGIN    
     SELECT @RequirementID = RequirementID FROM RequirementMaster WITH(NOLOCK) WHERE RequirementCode = @RequirementCode    
    END    
    
        ----------Select * from HiringStatusMaster    
             -----------   Hired Candidate List. Hired Status = 2    
     ;WITH CTE AS(    
             SELECT DISTINCT 
        MS.MultipleSelectionID,    
        CASE    
            WHEN @CompanyID = 1 OR (@CompanyID <> 1) THEN CMs.ClientName    
            ELSE '--'    
        END AS ClientName,    
        ISNULL(CCT.ClientContactName, '--') AS VendorManager,    
        ISNULL(CCT.ContactNumber, '') AS ContactNumber,    
        RM.RequirementCode,    
        RM.RequirementID,    
        JT.JobTitleText,    
        CM.CandidateID,    
        ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), CM.Email) AS CandidateName,    
        CM.Email,    
        CM.Home,    
        CM.Mobile,    
        CM.Fax,    
        CM.Work,    
        CM.WorkExt,    
        MS.ActionTakenDate,    
        UM.DisplayUserName AS SubmittedBy,    
        AM.ActionName AS CurrentAction,    
        CASE WHEN SM.SubmissionStatus = 1 THEN 'Pending' ELSE 'Submitted' END AS SubmissionStatus,    
        ActM.DisplayUserName AS AccountManager,    
        CTM.CityName + ', ' + STM.StateShortName AS Location,    
        '' AS HireType,    
        RM.ClientJobCode,    

        -- Hiring Managers
        HiringManagers = STUFF(
            (
                SELECT CONCAT('; ', CHMM.ClientHiringManagerName)
                FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)
                INNER JOIN RequirementHiringManagerTxn RHMT ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID
                WHERE RHMT.RequirementID = RM.RequirementID
                FOR XML PATH('')
            ), 1, 1, ''
        ),

        -- Hiring Manager Locations
        HiringManagerLocations = STUFF(
            (
                SELECT 
                    CASE 
                        WHEN EXISTS (
                            SELECT 1 
                            FROM ClientHiringManagerMaster aCHMM 
                            LEFT JOIN ClientHiringManagerContactTxn aCHMCT ON aCHMM.ClientHiringManagerID = aCHMCT.ClientHiringManagerID 
                            LEFT JOIN AddressMaster aCHADM ON aCHADM.AddressID = aCHMCT.AddressID 
                            LEFT JOIN ZIPCodeMaster aCHZM ON aCHZM.ZIPCodeID = aCHADM.ZIPCodeID 
                            LEFT JOIN CityMaster aCHCM ON aCHCM.CityID = aCHZM.CityID 
                            LEFT JOIN StateMaster aCHSM ON aCHSM.StateID = aCHCM.StateID 
                            WHERE aCHMM.ClientHiringManagerID = CHMM.ClientHiringManagerID
                        )
                        THEN '; ' + ISNULL(NULLIF(CONCAT(CHCM.CityName, 
                            CASE WHEN CHCM.CityName <> '' AND CHSM.StateShortName <> '' THEN ', ' ELSE '' END, 
                            CHSM.StateShortName), ' '), '--')
                        ELSE CONCAT('; ', '--')
                    END
                FROM ClientHiringManagerMaster CHMM 
                INNER JOIN RequirementHiringManagerTxn RHMT ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID 
                LEFT JOIN ClientHiringManagerContactTxn CHMCT ON CHMM.ClientHiringManagerID = CHMCT.ClientHiringManagerID 
                LEFT JOIN AddressMaster CHADM ON CHADM.AddressID = CHMCT.AddressID 
                LEFT JOIN ZIPCodeMaster CHZM ON CHZM.ZIPCodeID = CHADM.ZIPCodeID 
                LEFT JOIN CityMaster CHCM ON CHCM.CityID = CHZM.CityID 
                LEFT JOIN StateMaster CHSM ON CHSM.StateID = CHCM.StateID 
                WHERE RHMT.RequirementID = RM.RequirementID
                FOR XML PATH('')
            ), 1, 1, ''
        ),

        -- Hiring Manager Departments
        HiringManagerDepartments = STUFF(
            (
                SELECT 
                    CASE 
                        WHEN EXISTS (SELECT 1 FROM DepartmentMaster DM WHERE DM.DepartmentID = CHMM.DepartmentID)
                        THEN '; ' + (SELECT DM.DepartmentName FROM DepartmentMaster DM WHERE DM.DepartmentID = CHMM.DepartmentID)
                        ELSE CONCAT('; ', '--')
                    END
                FROM ClientHiringManagerMaster CHMM 
                INNER JOIN RequirementHiringManagerTxn RHMT ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID
                WHERE RHMT.RequirementID = RM.RequirementID
                FOR XML PATH('')
            ), 1, 1, ''
        ),

        RequirementLocation = COALESCE(ReqLoc.City + ', ', '') + COALESCE(ReqLoc.StateShortName + ' ', ''),
        NULL AS ProjectStartDate,    
        SP.CompanyName AS SupportProvider,
        DM.DepartmentName AS JobDepartment

    FROM Selection S WITH (NOLOCK)
    INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
    INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
    INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
    INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
    INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
    INNER JOIN JobTitleMaster JT ON JT.JobTitleID = RM.JobTitleID
    INNER JOIN ClientMaster CMs WITH (NOLOCK) ON CMs.ClientID = RM.ClientID
    LEFT JOIN CompanyMaster COMs WITH (NOLOCK) ON COMs.CompanyID = CM.CompanyID
    LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID
    LEFT JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID
    INNER JOIN ActionMaster AM WITH (NOLOCK) ON SS.ActionID = AM.ActionID
    LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
    LEFT JOIN vw_RequirementLocation ReqLoc WITH (NOLOCK) ON ReqLoc.RequirementID = RM.RequirementID
    LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = MS.UserID
    LEFT JOIN SubmissionTxn ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
    LEFT JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
    LEFT JOIN UserMaster ActM WITH (NOLOCK) ON ActM.UserID = RUT.AccountManager
    LEFT JOIN CityMaster CTM WITH (NOLOCK) ON CTM.CityID = ReqLoc.CityID
    LEFT JOIN StateMaster STM WITH (NOLOCK) ON STM.StateID = ReqLoc.StateID
    LEFT JOIN CompanyMaster SP WITH (NOLOCK) ON SP.CompanyID = RM.CompanyID
    LEFT JOIN DepartmentMaster DM WITH (NOLOCK) ON DM.DepartmentID = RM.DepartmentID
		  WHERE      
     SS.ActionID = 3      
                   AND Ms.actionTaken = 3      
                   AND SM.SubmissionStatus = 2  
				   AND ((RM.CompanyID = 1))      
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
        AND RM.RequirementID = @RequirementID    
         ))    

                   AND RST.StatusID <> 10    
				    AND ((@DepartmentID IS NOT NULL AND @DepartmentID > 0 AND DM.DepartmentID = @DepartmentID)    
      OR ((@DepartmentID IS NULL OR @DepartmentID = 0) AND 1=1))    
      AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND RM.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))    
      AND ((@LocationID IS NOT NULL    
        AND ReqLoc.StateID IN (SELECT CAST(Data AS INT) FROM dbo.Split(@LocationID, ','))) OR (@LocationID IS NULL AND 1 = 1))    
 and (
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
        SELECT COUNT(0) OVER() AS TotalCount,* FROM CTE    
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
                END DESC,              
                CASE              
                    WHEN @OrderBy = 'MultipleSelectionID'              
                        AND @SortBy = 0              
                    THEN MultipleSelectionID              
                END ASC,              
                CASE              
                    WHEN @OrderBy = 'MultipleSelectionID' AND @SortBy = 1              
                    THEN MultipleSelectionID              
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
             OFFSET @FIRSTRECORD ROWS    
             FETCH NEXT @PAGESIZE ROWS ONLY OPTION (RECOMPILE);  

             SET NOCOUNT OFF;    
         END TRY    
         BEGIN CATCH    
             EXEC uspErrorHandling;    
         END CATCH;    
     END;

GO

