
      
      
      
CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_ContigentHireList]       
      
/*      
Author  : Brijesh      
Created On : 06 June 2025 
Description : AdminHeader HireStatus details...............       
*/    
/*----------------------------------------------------------------------------------------------------      
Update History :-      
----------------------------------------------------------------------------------------------------      
SrNo.      UpdatedDate              UpdatedBy                  Description           
1.         06-June-2025            Brijesh                    Pfizer dashboard issue resolved

----------------------------------------------------------------------------------------------------      
*/ 
--declare    
@PageNo     INT      = 1,      
@PageSize    INT      = 10,     
@StartDate      DATETIME = NULL,   
@EndDate        DATETIME = NULL,   
@LocationID    VARCHAR(1000) = '0',      
@HiringStatusID   INT      = 0,      
@CompanyID    INT      = 0,      
@ClientID    INT      = 0,      
@RequirementID   INT      = 0,      
@ContractTypeID   INT      = 0,      
@IsHeadCount   INT      = 0,      
@Flag     INT = 0,      
@DepartmentID   INT   = 0,      
@CostCenterNumber  VARCHAR(100) = NULL,      
@FlagStatus    INT = 1, --       
@IncludeTransfer  BIT =  0,    
@OrderBy VARCHAR(20) = 'HiringManagers',          
@SortBy BIT = 0 --Asc=0 ,desc=1          
,@SearchText VARCHAR(150)='""'          
,@FilterText VARCHAR(250)=NULL     
AS      
     BEGIN      
         BEGIN TRY      
  SET NOCOUNT ON;      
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
      
             --IF @StartDate IS NULL      
             --    BEGIN      
             --        SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()));      
             --    END;      
             --IF @EndDate IS NULL      
             --    BEGIN      
             --        SET @EndDate = GETDATE();      
             --    END;      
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
             --ELSE      
             --    BEGIN      
             --        INSERT INTO @tmpLocation(LocationID)      
             --               SELECT CityID      
             --               FROM CityMAster WITH (NOLOCK);      
             --    END;      
         
             ----------Select * from HiringStatusMaster      
             -----------   Hired Candidate List. Hired Status = 2      
     ;WITH CTE AS(      
             SELECT       DISTINCT              VGAH.MultipleSelectionID,      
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
                     CASE WHEN EPSD.EmploymentProjectStatusMasterID IN (1,15)       
       THEN CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE)      
       WHEN EPSD.EmploymentProjectStatusMasterID = 16      
          THEN CAST(ISNULL(EPSD.SelectedForConversionDate, ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate)) AS DATE)      
       ELSE       
       CAST (ISNULL(enddate.EEDate, ISNULL(E.ModifiedDate, oam.OfferAcceptedEndDate)) AS DATE) END as ActionTakenDate    ,      
                    --,UM.DisplayUserName as SubmittedBy -commented by nehal       
                     SubmittedBy = VGAH.DisplayUserName,         
                    VGAH.ActionName AS CurrentAction,      
                    SubmissionStatus = EPSM.EmploymentProjectStatusText,      
     VGAH.ClientID,      
                    ActM.DisplayUserName AS AccountManager,      
                    CTM.CityName+', '+STM.StateShortName AS Location,      
    CASE WHEN OAM.ContractTypeID = 1 THEN 'Direct' ELSE 'Contingent' END HireType,      
    VGAH.ClientJobCode,      
    HiringManagers = STUFF      
            (      
                (      
                    SELECT CONCAT('; ', CHMM.ClientHiringManagerName)      
                    FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)      
      INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID      
                    WHERE VGAH.RequirementID = RHMT.RequirementID      
                    FOR XML PATH('')      
                )      
                , 1, 1, ''      
            ),      
            HiringManagerLocations = STUFF      
            (      
                (      
              SELECT       
                        CASE      
                            WHEN EXISTS      
                            (      
                                SELECT 1      
                                FROM ClientHiringManagerMaster aCHMM WITH (NOLOCK)      
                                    LEFT JOIN ClientHiringManagerContactTxn aCHMCT WITH (NOLOCK) ON aCHMM.ClientHiringManagerID = aCHMCT.ClientHiringManagerID      
                                    LEFT JOIN AddressMaster aCHADM WITH (NOLOCK) ON aCHADM.AddressID = aCHMCT.AddressID      
                                    LEFT JOIN ZIPCodeMaster aCHZM WITH (NOLOCK) ON aCHZM.ZIPCodeID = aCHADM.ZIPCodeID      
                                    LEFT JOIN CityMaster aCHCM WITH (NOLOCK) ON aCHCM.CityID = aCHZM.CityID      
                                    LEFT JOIN StateMaster aCHSM WITH (NOLOCK) ON aCHSM.StateID = aCHCM.StateID      
                                WHERE aCHMM.ClientHiringManagerID = CHMM.ClientHiringManagerID      
                            )      
                            THEN '; ' +      
                            (      
                                SELECT TOP 1 ISNULL(NULLIF(CONCAT(CHCM.CityName,       
        CASE WHEN CHCM.CityName <> '' AND CHSM.StateShortName <> '' THEN ', ' ELSE '' END      
        , NULLIF(CONCAT(CHSM.StateShortName, ''), '')), ' '), '--')      
                                FROM ClientHiringManagerMaster aCHMM WITH (NOLOCK)      
                                    LEFT JOIN ClientHiringManagerContactTxn aCHMCT WITH (NOLOCK) ON aCHMM.ClientHiringManagerID = aCHMCT.ClientHiringManagerID      
                                    LEFT JOIN AddressMaster aCHADM WITH (NOLOCK) ON aCHADM.AddressID = aCHMCT.AddressID      
                                    LEFT JOIN ZIPCodeMaster aCHZM WITH (NOLOCK) ON aCHZM.ZIPCodeID = aCHADM.ZIPCodeID      
                                    LEFT JOIN CityMaster aCHCM WITH (NOLOCK) ON aCHCM.CityID = aCHZM.CityID      
                                    LEFT JOIN StateMaster aCHSM WITH (NOLOCK) ON aCHSM.StateID = aCHCM.StateID      
                                WHERE aCHMM.ClientHiringManagerID = CHMM.ClientHiringManagerID      
                            )      
                            ELSE CONCAT('; ', '--')      
                        END      
                    FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)      
                        INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID      
                        LEFT JOIN ClientHiringManagerContactTxn CHMCT WITH (NOLOCK) ON CHMM.ClientHiringManagerID = CHMCT.ClientHiringManagerID      
                        LEFT JOIN AddressMaster CHADM WITH (NOLOCK) ON CHADM.AddressID = CHMCT.AddressID      
                        LEFT JOIN ZIPCodeMaster CHZM WITH (NOLOCK) ON CHZM.ZIPCodeID = CHADM.ZIPCodeID      
                        LEFT JOIN CityMaster CHCM WITH (NOLOCK) ON CHCM.CityID = CHZM.CityID      
                        LEFT JOIN StateMaster CHSM WITH (NOLOCK) ON CHSM.StateID = CHCM.StateID      
                    WHERE VGAH.RequirementID = RHMT.RequirementID      
          FOR XML PATH('')      
                )      
                , 1, 1, ''      
            ),      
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
                                SELECT TOP 1 DM.DepartmentName      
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
        RequirementLocation =  COALESCE(CTM.CityName+', ', '')+COALESCE(STM.StateShortName+' ', '')       
      ,ISNULL(E.EmploymentStartDate,ISNULL(OAM.OfferAcceptedStartDate, '')) AS ProjectStartDate,      
      
      CONVERT(VARCHAR(15),ISNULL(enddate.EEDate,OAM.OfferAcceptedEndDate),101) as ProjectEndDate,      
      
     --SP.CompanyName as SupportProvider      
      ISNULL(dbo.UDF_GetCandidateSourceName(VGAH.CandidateID),'--') AS SupportProvider,      
      VGAH.EmployeeSID      
      ,DM.DepartmentName as JobDepartment, VGAH.CandidateCode    
             FROM [VW_GeneralisedAdminHeader] AS VGAH WITH (NOLOCK)      
    INNER JOIN RequirementMASter RM WITH (NOLOCK) ON VGAH.RequirementID = rm.RequirementID          
    LEFT JOIN JobTitleMASter JTM WITH (NOLOCK) ON RM.JobTitleID = JTM.JobTitleID      
       LEFT JOIN MultipleSelection subMS WITH (NOLOCK) ON subMS.SelectionID=VGAH.SelectionID AND subMS.ActionTaken=3      
       INNER JOIN OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = VGAH.MultipleSelectionID      
                   INNER JOIN OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID      
                   INNER JOIN HiringStatusMaster AS HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID      
       LEFT OUTER JOIN UserMaster ActM WITH (NOLOCK) ON ActM.UserID = VGAH.AccountManager      
       INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID      
       LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID      
                   LEFT OUTER JOIN Employment E WITH (NOLOCK) ON EOATXN.EmploymentOATXNID = E.EmploymentOATXNID      
      LEFT OUTER JOIN      
      (      
     SELECT EmploymentOATXNID,      
                        EmploymentExpectedEndDate AS EEDate,      
                        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank      
      FROM EmploymentEnd WITH (NOLOCK)      
      ) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID      
                    AND enddate.destrank = 1         
                  LEFT OUTER JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID      
                  --LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK) ON CCTX.CandidateID = CM.CandidateID      
      LEFT JOIN vw_RequirementLocation RML WITH (NOLOCK) ON RML.RequirementID= VGAH.RequirementID      
      LEFT JOIN DepartmentMaster DM WITH (NOLOCK) ON DM.DepartmentID= VGAH.DepartmentID            
                  LEFT JOIN AddressMaster ADM WITH (NOLOCK) ON ADM.AddressID = RML.AddressID      
                  LEFT JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID = ADM.ZIPCodeID      
                  LEFT JOIN CityMaster CTM WITH (NOLOCK) ON CTM.CityID = ZM.CityID      
                  LEFT JOIN StateMaster STM WITH (NOLOCK) ON STM.StateID = CTM.StateID      
           
     LEFT JOIN @tmpLocation tt ON tt.LocationID = RML.CityID      
     LEFT JOIN vw_AddressDetail VAD1 WITH (NOLOCK) ON VAD1.AddressID= RML.AddressID       
     LEFT OUTER JOIN      
             (      
                 SELECT DISTINCT S.CandidateID,      
                        TCT.CreatedDate      
                 FROM TransferredCandidateTxn TCT WITH (NOLOCK)      
                      INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON TCT.OldMultipleSelectionID = MS1.MultipleSelectionID      
                      INNER JOIN Selection S WITH (NOLOCK) ON MS1.SelectionID = S.SelectionID      
       GROUP BY S.CandidateID,TCT.CreatedDate      
             ) TransferredReqDtl ON TransferredReqDtl.CandidateID = VGAH.CandidateID      
     WHERE 
	  VGAH.ActionID = 7
                AND VGAH.actionTaken = 7
                AND OAM.HiringStatusID = 2
				 AND EPSD.EmploymentProjectStatusMasterID IN(1,17)
				 AND VGAH.StatusID <> 10 
				 AND ((EPSD.EmploymentProjectStatusMasterID = 17 AND ISNULL(ISNULL(ISNULL(TransferredReqDtl.CreatedDate, enddate.EEDate), E.ModifiedDate), E.CreatedDate) BETWEEN @StartDate AND @EndDate)
					OR (CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) between @StartDate AND @EndDate))
                AND RM.ClientID = @ClientID AND RM.CompanyID =@CompanyID	 
				AND ((@DepartmentID = 0 AND 1 = 1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))								
				AND ((@RequirementID = 0 AND 1 = 1) OR (@RequirementID > 0 AND RM.RequirementID = @RequirementID))
				 AND ((@LocationID IS NOT NULL AND VAD1.StateID IN  
                                                        (  
                                            SELECT CAST(Data AS INT)  
                                                          FROM dbo.Split(@LocationID, ',')  
                                                        )) OR (@LocationID IS NULL AND 1 = 1))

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
       )      
       SELECT COUNT(0) OVER() AS TotalCount,* FROM CTE      
           ORDER BY   CASE               
    WHEN @OrderBy = 'RequirementCode'              
     AND @SortBy = 0              
     THEN RequirementCode              
    END ASC              
   ,CASE               
    WHEN @OrderBy = 'RequirementCode'              
     AND @SortBy = 1              
     THEN RequirementCode              
    END DESC               
    ,CASE               
    WHEN @OrderBy = 'ClientJobCode'              
     AND @SortBy = 0              
     THEN ClientJobCode              
    END ASC              
   ,CASE               
    WHEN @OrderBy = 'ClientJobCode'              
     AND @SortBy = 1              
     THEN ClientJobCode              
    END DESC               
                  
   ,CASE               
    WHEN @OrderBy = 'JobTitleText'              
     AND @SortBy = 0              
     THEN JobTitleText              
    END ASC              
   ,CASE               
    WHEN @OrderBy = 'JobTitleText'              
     AND @SortBy = 1              
     THEN JobTitleText              
    END DESC               
              
   ,CASE               
    WHEN @OrderBy = 'Location'              
     AND @SortBy = 0              
     THEN Location              
    END ASC              
   ,CASE               
    WHEN @OrderBy = 'Location'              
     AND @SortBy = 1              
     THEN Location         
    END DESC               
   ,CASE               
    WHEN @OrderBy = 'HiringManagers'              
     AND @SortBy = 0              
     THEN HiringManagers              
    END ASC              
   ,CASE               
  WHEN @OrderBy = 'HiringManagers'              
     AND @SortBy = 1              
     THEN HiringManagers              
    END DESC               
   ,CASE               
    WHEN @OrderBy = 'HiringManagerDepartments'              
     AND @SortBy = 0              
     THEN HiringManagerDepartments              
    END ASC              
   ,CASE               
    WHEN @OrderBy = 'HiringManagerDepartments'              
     AND @SortBy = 1              
     THEN HiringManagerDepartments              
    END DESC               
   ,CASE               
    WHEN @OrderBy = 'HiringManagerLocations'              
     AND @SortBy = 0              
     THEN HiringManagerLocations              
    END ASC              
   ,CASE          
    WHEN @OrderBy = 'HiringManagerLocations'              
     AND @SortBy = 1              
     THEN HiringManagerLocations              
    END DESC               
   ,CASE               
    WHEN @OrderBy = 'ContactNumber'              
     AND @SortBy = 0              
     THEN ContactNumber              
    END ASC              
   ,CASE               
    WHEN @OrderBy = 'ContactNumber'              
     AND @SortBy = 1              
     THEN ContactNumber              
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

