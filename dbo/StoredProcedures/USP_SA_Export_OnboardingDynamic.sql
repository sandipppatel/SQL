

CREATE PROCEDURE [dbo].[USP_SA_Export_OnboardingDynamic]
 --=============================================
 --Author: Brijesh Dixit
 --Create date: 10 Apr 2025
 --Description: Get Candidate Onboarding summary for report with checklist binded....../Replicated from SA
 --EXEC [USP_SA_Export_OnboardingDynamic] NULL, NULL, 0,0
 -- Change History
--Sr.No		Updated date		Updated By		Description 
-- 1.		16/07/2023			Ravisha			made changes to add columns and check for requirementid	
-- 2.		17 Jul 2023			Brijesh			added country parameter for CAB 9698	
-- 3.		27-Sep-2023			Brijesh			  CAB 9943 (Added Open date field)

 --=============================================
 @StartDate DATETIME = NULL,
@EndDate   DATETIME = NULL,
@ClientID  INT      = 0,
@ClientAccountID INT = 0,
@RequirementID INT = 0,
@CountryID INT = 0
AS    
BEGIN    
 BEGIN TRY    
 SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED    
   SET NOCOUNT ON;  
           
             DECLARE @columns NVARCHAR(MAX)= '', @sql NVARCHAR(MAX)= '', @columns1 NVARCHAR(MAX)= '', @sql1 NVARCHAR(MAX)= '', @sqlWHERE NVARCHAR(MAX)= '', @sql1WHERE NVARCHAR(MAX)= '';
             SELECT @columns+=QUOTENAME(CONCAT(OnboardingCheckListName, ' Initiated '))+','
             FROM OnboardingCheckList WITH(NOLOCK)
             WHERE IsActive = 1 
             ORDER BY OnboardingCheckListName;
             SELECT @columns1+=QUOTENAME(CONCAT(OnboardingCheckListName, ' Completed '))+','
             FROM OnboardingCheckList WITH(NOLOCK)
             WHERE IsActive = 1
             ORDER BY OnboardingCheckListName;

             -- remove the last comma
             SET @columns1 = LEFT(@columns1, LEN(@columns1) - 1);
             SET @columns = @columns + @columns1;
                         SET @sql = '
SELECT * FROM   
(
    SELECT DISTINCT  [RequirementCode] AS [SA Code] , 
					 [JPMCRequisition] AS [Client Code],  
					 [JobTitle] AS [Job Title], 
					 [JobCategory] AS [Job Category],
					 PositionsOpened AS [Position],
					 [Candidate],
					 convert(varchar(12),SubmissionDate,101) AS [Submission Date], 
                     convert(varchar(12),Interview1,101) AS [Interview Date],
					 [HiringManager] AS [Hiring Manager],
                     [Department],ShortLocation AS [Location],
					 SiteTourDate AS [Site Tour Date],
					 convert(varchar(12),CreatedDate,101) AS [Job Creation Date],	
					 RequirementOpenDate AS [Open Date],				 
					 convert(varchar(12),DueDate,101) AS [Due Date],
					 convert(varchar(12),ActionTakenDate,101) AS [Action Taken Date],
				     convert(varchar(12),OfferDate,101) AS [Offer Date],                            								
					 convert(varchar(12),CLT.SDT,101) AS SDT,
					 convert(varchar(12),CLT.EDT,101) AS EDT,
					 CLT.OnboardingCheckListName + '' Initiated'' AS OnboardingCheckListName,
				     convert(varchar(12),DrugTestCompleted,101) As [Drug Check Completed],
					 convert(varchar(12),BackGroundCompleted,101) AS [Background Check Completed]
	FROM [dbo].[vw_SA_JPMC_OnBoarding] WITH (NOLOCK)
		   LEFT JOIN(		    
             SELECT DepartmentID,
                    Z.ZIPCodeID,
				RM.RequirementID AS ReqID
             FROM RequirementMaster RM WITH (NOLOCK)
                  INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
                  INNER JOIN AddressMaster AM WITH (NOLOCK) ON AM.AddressID = RL.AddressID
                  INNER JOIN ZIPCodeMaster Z WITH (NOLOCK) ON Z.ZIPCodeID = AM.ZIPCodeID
		   ) ReqDtl ON ReqDtl.ReqID = RequirementID 
		   LEFT JOIN 
			(
			SELECT DISTINCT
                    OC.OnboardingCheckListName AS OnboardingCheckListName,
                    OCM.ClientID AS CID,
                    CASE WHEN OfferAcceptedID = 0 THEN NULL ELSE CAST(OCD.StartDate AS DATE) END AS SDT,
                    CASE WHEN OfferAcceptedID = 0 THEN NULL ELSE CAST(OCD.EndDate AS DATE) END AS EDT,
				OfferAcceptedID,
				OCM.DepartmentID, OCM.LocationID, OCM.OnboardingCheckListClientMappingTxnID
             FROM OnboardingCheckList OC WITH (NOLOCK)
                  INNER JOIN OnboardingCheckListClientMappingTxn OCM WITH (NOLOCK) ON OCM.OnboardingCheckListID = OC.OnboardingCheckListID
                  INNER JOIN ClientMaster CM WITH (NOLOCK) ON Cm.ClientID = OCM.ClientID
                  INNER JOIN OfferAcceptedChecklistDateTxn OCD WITH (NOLOCK) ON OC.OnboardingCheckListID = OCD.CheckListMasterId                                                                               
                                                                                     AND OfferAcceptedID = OfferAcceptedID
             WHERE OC.IsActive = 1 
) CLT  ON CLT.OfferAcceptedID = OfferID AND CLT.CID = ClientID AND CLT.DepartmentID = ReqDtl.DepartmentID
			AND CLT.LocationID = ReqDtl.ZIPCodeID ';
			SET @sqlWHERE = 'WHERE'
             IF @StartDate IS NOT NULL
                AND @EndDate IS NOT NULL                
                 BEGIN
                     SET @sqlWHERE = @sqlWHERE + ' ((CAST([ActionTakenDate] AS DATE) BETWEEN CAST('''+CONVERT(NVARCHAR(11), @StartDate, 121) +''' AS DATE) 
										AND  CAST('''+CONVERT(NVARCHAR(11), @EndDate, 121) +''' AS DATE)) OR
										(CAST(OfferDate AS DATE) BETWEEN CAST('''+CONVERT(NVARCHAR(11), @StartDate, 121) +''' AS DATE) 
										AND  CAST('''+CONVERT(NVARCHAR(11), @EndDate, 121) +''' AS DATE)) ) '
				END
				
				IF (@ClientID IS NOT NULL AND @ClientID > 0)
				BEGIN
					IF (@sqlWHERE <> 'WHERE')
					BEGIN
						SET @sqlWHERE = @sqlWHERE + ' AND '
					END
					SET @sqlWHERE = @sqlWHERE + ' CAST(ClientID AS INT) = CAST('+CAST(@ClientID AS NVARCHAR(10))+' AS INT) '
				END
				ELSE
				BEGIN 
					IF (@sqlWHERE <> 'WHERE')
					BEGIN
						SET @sqlWHERE = @sqlWHERE + ' AND '
					END
					SET @sqlWHERE = @sqlWHERE + ' ClientID <> 110'
				END
				
				IF (@ClientAccountID IS NOT NULL AND @ClientAccountID > 0)
				BEGIN
				IF (@sqlWHERE <> 'WHERE')
					BEGIN
						SET @sqlWHERE = @sqlWHERE + ' AND '
					END
					SET @sqlWHERE = @sqlWHERE + ' ClientAccountTypeID = CAST('+CAST(@ClientAccountID AS NVARCHAR(10)) + ' AS INT) '; 
				END

				IF (@RequirementID IS NOT NULL AND @RequirementID > 0)
				BEGIN
					IF (@sqlWHERE <> 'WHERE')
					BEGIN
						SET @sqlWHERE = @sqlWHERE + ' AND '
					END
					SET @sqlWHERE = @sqlWHERE + ' RequirementID = CAST('+CAST(@RequirementID AS NVARCHAR(10)) + ' AS INT) '; 
				END

				IF (@CountryID IS NOT NULL AND @CountryID > 0)
				BEGIN
					IF (@sqlWHERE <> 'WHERE')
					BEGIN
						SET @sqlWHERE = @sqlWHERE + ' AND '
					END
					SET @sqlWHERE = @sqlWHERE + ' CountryID = CAST('+CAST(@CountryID AS NVARCHAR(10)) + ' AS INT) '; 
				END

				IF (@sqlWHERE = 'WHERE')
				BEGIN
					SET @sqlWHERE = ' ';
				END

				SET @sqlWHERE = @sqlWHERE+ '  ) t
									PIVOT(
										MIN(SDT)
										FOR OnBoardingCheckListName IN ('+@columns+')
								) AS pivot_table';                
            
             SET @sql = @sql + @sqlWHERE;
             SET @sql1 = '
SELECT * FROM   
(
    SELECT DISTINCT [RequirementCode] AS [SA Code] , 
					[JPMCRequisition] AS [Client Code],  [JobTitle] AS [Job Title], 
					[JobCategory] AS [Job Category],PositionsOpened AS [Position],[Candidate],
					 convert(varchar(12),SubmissionDate,101) AS [Submission Date], 
                     convert(varchar(12),Interview1,101) AS [Interview Date],
					[HiringManager] AS [Hiring Manager],
                    [Department],ShortLocation AS [Location],
					SiteTourDate AS [Site Tour Date],
					convert(varchar(12),CreatedDate,101) AS [Job Creation Date],	
					RequirementOpenDate AS [Open Date],				 
					 convert(varchar(12),DueDate,101) AS [Due Date],
					 convert(varchar(12),ActionTakenDate,101) AS [Action Taken Date],
				     convert(varchar(12),OfferDate,101) AS [Offer Date],									                                 								
					 convert(varchar(12),CLT.SDT,101) AS SDT,
					 convert(varchar(12),CLT.EDT,101) AS EDT,
					 CLT.OnboardingCheckListName + '' Initiated'' AS OnboardingCheckListName,
				     convert(varchar(12),DrugTestCompleted,101) As [Drug Check Completed],
					 convert(varchar(12),BackGroundCompleted,101) AS [Background Check Completed]
    FROM [dbo].[vw_SA_JPMC_OnBoarding] WITH (NOLOCK)
		  LEFT JOIN(		    
             SELECT DepartmentID,
                    Z.ZIPCodeID,
				RM.RequirementID AS ReqID
             FROM RequirementMaster RM WITH (NOLOCK)
                  INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
                  INNER JOIN AddressMaster AM WITH (NOLOCK) ON AM.AddressID = RL.AddressID
                  INNER JOIN ZIPCodeMaster Z WITH (NOLOCK) ON Z.ZIPCodeID = AM.ZIPCodeID
		   ) ReqDtl ON ReqDtl.ReqID = RequirementID
		   LEFT JOIN 
			(
			SELECT DISTINCT
                    OC.OnboardingCheckListName AS OnboardingCheckListName,
                    OCM.ClientID AS CID,
                    CASE WHEN OfferAcceptedID = 0 THEN NULL ELSE CAST(OCD.StartDate AS DATE) END AS SDT,
                    CASE WHEN OfferAcceptedID = 0 THEN NULL ELSE CAST(OCD.EndDate AS DATE) END AS EDT,
				OfferAcceptedID,
				OCM.DepartmentID, OCM.LocationID, OCM.OnboardingCheckListClientMappingTxnID
             FROM OnboardingCheckList OC WITH (NOLOCK)
                  INNER JOIN OnboardingCheckListClientMappingTxn OCM WITH (NOLOCK) ON OCM.OnboardingCheckListID = OC.OnboardingCheckListID
                  INNER JOIN ClientMaster CM WITH (NOLOCK) ON Cm.ClientID = OCM.ClientID
                  INNER JOIN OfferAcceptedChecklistDateTxn OCD WITH (NOLOCK) ON OC.OnboardingCheckListID = OCD.CheckListMasterId                                                                               
                                                                                     AND OfferAcceptedID = OfferAcceptedID
             WHERE OC.IsActive = 1 
			) CLT  ON CLT.OfferAcceptedID = OfferID AND CLT.CID = ClientID AND CLT.DepartmentID = ReqDtl.DepartmentID
			AND CLT.LocationID = ReqDtl.ZIPCodeID ';

             -- execute the dynamic SQL
            SET @sql1WHERE = 'WHERE'
             IF @StartDate IS NOT NULL
                AND @EndDate IS NOT NULL                
                 BEGIN
                     SET @sql1WHERE = @sql1WHERE + ' ((CAST([ActionTakenDate] AS DATE) BETWEEN CAST('''+CONVERT(NVARCHAR(11), @StartDate, 121) +''' AS DATE) 
										AND  CAST('''+CONVERT(NVARCHAR(11), @EndDate, 121) +''' AS DATE)) OR
										(CAST(OfferDate AS DATE) BETWEEN CAST('''+CONVERT(NVARCHAR(11), @StartDate, 121) +''' AS DATE) 
										AND  CAST('''+CONVERT(NVARCHAR(11), @EndDate, 121) +''' AS DATE)) )'
				END

				IF (@ClientID IS NOT NULL AND @ClientID > 0)
				BEGIN
					IF (@sql1WHERE <> 'WHERE')
					BEGIN
						SET @sql1WHERE = @sql1WHERE + ' AND '
					END
					SET @sql1WHERE = @sql1WHERE + ' CAST(ClientID AS INT) = CAST('+CAST(@ClientID AS NVARCHAR(10))+' AS INT) '
				END
				ELSE
				BEGIN 
					IF (@sql1WHERE <> 'WHERE')
					BEGIN
						SET @sql1WHERE = @sql1WHERE + ' AND '
					END
					SET @sql1WHERE = @sql1WHERE + ' ClientID <> 110'
				END

				IF (@ClientAccountID IS NOT NULL AND @ClientAccountID > 0)
				BEGIN
					IF (@sql1WHERE <> 'WHERE')
					BEGIN
						SET @sql1WHERE = @sql1WHERE + ' AND '
					END
					SET @sql1WHERE = @sql1WHERE + ' ClientAccountTypeID = CAST('+CAST(@ClientAccountID AS NVARCHAR(10)) + ' AS INT) '; 
				END

				IF (@RequirementID IS NOT NULL AND @RequirementID > 0)
				BEGIN
					IF (@sql1WHERE <> 'WHERE')
					BEGIN
						SET @sql1WHERE = @sql1WHERE + ' AND '
					END
					SET @sql1WHERE = @sql1WHERE + ' RequirementID = CAST('+CAST(@RequirementID AS NVARCHAR(10)) + ' AS INT) '; 
				END

				IF (@CountryID IS NOT NULL AND @CountryID > 0)
				BEGIN
					IF (@sql1WHERE <> 'WHERE')
					BEGIN
						SET @sql1WHERE = @sql1WHERE + ' AND '
					END
					SET @sql1WHERE = @sql1WHERE + ' CountryID = CAST('+CAST(@CountryID AS NVARCHAR(10)) + ' AS INT) '; 
				END


				IF (@sql1WHERE = 'WHERE')
				BEGIN
					SET @sql1WHERE = ' ';
				END
             
                SET @sql1WHERE = @sql1WHERE+') t 
													PIVOT(
										MIN(EDT)
										FOR OnBoardingCheckListName IN ('+@columns+')
									) AS pivot_table';
                 
             SET @sql1 = @sql1 + @sql1WHERE;
             DECLARE @sqlFinal NVARCHAR(MAX)= @sql+' UNION '+@sql1;
             EXECUTE sp_executesql
                     @sqlFinal;

 SET NOCOUNT OFF;    
 END TRY    
 BEGIN CATCH    
  IF (@@ERROR<>0)    
  BEGIN     
   EXEC uspErrorHandling    
  End     
 END CATCH;    
END

GO

