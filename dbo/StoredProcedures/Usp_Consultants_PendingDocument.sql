CREATE PROCEDURE [Usp_Consultants_PendingDocument]
/*
	Author		:	Sandip and Haresh
	Created date:	24-Sept-2014
	Description :	Get Consultans pending documents list...
 	Parameters	:	Exec [Usp_Consultants_PendingDocument] 
 						@PageNo =1,
						@PageSize =2000,
						@CandidateID =0,
						@RequirementID =0,
						@ClientID =0,	
						@ContractTypeID =0,
						@StartDate =NULL,--'2015-01-01 00:00:00',
						@EndDate =NULL,--'2015-12-31 00:00:00',
						@EmployeesStatus =4,
						@OnlyTerminated =0,
						@IncludeTerminated =0,						
						@AccountType = 1
*/
 --Declare
 	@PageNo INT = 1,
	@PageSize INT=20,
	@CandidateID INT =0,
	@RequirementID INT =0,
	@ClientID INT = 0, -----------  RCI = 110 , Amway = 161, SANOFI = 115
	@ContractTypeID INT =0,
	@StartDate VARCHAR(20)=null,
	@EndDate VARCHAR(20)=null,
	@EmployeesStatus INT=0,	-----------  Employment Project Status
	@OnlyTerminated BIT=0,  ------------   Only Terminated 
	@IncludeTerminated BIT=0, ------------- Include Terminated
	@AccountType INT = 1 ------ RCI or Talon
	
AS       
BEGIN          
	BEGIN TRY
	SET NOCOUNT ON; 
		
		
		
	DECLARE @cnt INT = 0, @firstRecord INT
	SET @firstRecord = (@pageNo - 1) * @pageSize  

	IF OBJECT_ID('tempdb..#Temp_Employees') IS NOT NULL
		BEGIN
			DROP TABLE #Temp_Employees
		END

	IF OBJECT_ID('tempdb..#TempSelectionID') IS NOT NULL
		BEGIN
			DROP TABLE #TempSelectionID 
		END

	CREATE TABLE #TempSelectionID (SelectionID INT,cnt INT )
	Create TABLE #Temp_Employees (SelectionID INT,CandidateID INT ,RequirementID INT ,ClientID INT ,ContractTypeID INT,
					EmploymentStartDate DATETIME,EmploymentEndDate DATETIME,ClientAccountTypeID INT,
					EmploymentProjectStatusMasterID INT,HiringStatusID INT)

	INSERT INTO #Temp_Employees(SelectionID,CandidateID,RequirementID,ClientID,ContractTypeID,EmploymentStartDate,EmploymentEndDate,ClientAccountTypeID,EmploymentProjectStatusMasterID,HiringStatusID)
		SELECT 	DISTINCT S.SelectionID,
					CM.CandidateID,
					RM.RequirementID,
					CL.ClientID,
					OAM.ContractTypeID,
					E.EmploymentStartDate   ,
					EmploymentEndDate  = ISNULL(enddate.EEDate,OAM.OfferAcceptedEndDate)  
					,Cl.ClientAccountTypeID
					,EPSD.EmploymentProjectStatusMasterID
					,HSM.HiringStatusID
					FROM Selection S WITH(NOLOCK)
					inner join SingleSelection SS WITH(NOLOCK)
						ON S.SelectionID=SS.SelectionID
					inner join CandidateMaster CM WITH(NOLOCK)
						ON CM.CandidateID=S.CandidateID
					inner join RequirementMaster RM WITH(NOLOCK)
						ON S.RequirementID=RM.RequirementID
					inner join ClientMaster CL WITH(NOLOCK)
						ON RM.ClientID=CL.ClientID
					inner join MultipleSelection MS WITH(NOLOCK)
						ON MS.SelectionID=S.SelectionID
					inner join OfferAcceptedTXN OAT WITH(NOLOCK)
						ON OAT.MultipleSelectionID=MS.MultipleSelectionID
					inner join OfferAcceptedMaster OAM WITH(NOLOCK)
						ON OAM.OfferAcceptedID=OAT.OfferAcceptedID
					left outer join EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK)
						ON EOTxn.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID
					inner join HiringStatusMaster HSM WITH(NOLOCK)
						ON HSM.HiringStatusID=OAM.HiringStatusID
					LEFT JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)
						ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID
					LEFT JOIN CandidateContactTxn CCTX WITH(NOLOCK)
						ON CCTX.CandidateID=CM.CandidateID --Change made by Nehal
					LEFT OUTER JOIN Employment E WITH(NOLOCK)
						ON EOTxn.EmploymentOATXNID=E.EmploymentOATXNID
					LEFT OUTER JOIN (
							SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,
								ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
								FROM EmploymentEnd  
                    
					) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID and enddate.destrank = 1
					WHERE SS.ActionID=7	AND MS.ActionTaken=7  
						AND (((@ClientID IS NOT NULL AND @ClientID <> 0 AND @ClientID <> 110 )AND CL.ClientID = @ClientID ) 
							OR
								((@ClientID IS NOT NULL AND @ClientID <> 0 AND @ClientID = 110 )AND CL.ClientID = @ClientID AND (OAM.OfferAcceptedEndDate >= GETDATE() OR OAM.OfferAcceptedEndDate IS NULL )) 
							OR
						((@ClientID IS NULL OR @ClientID = 0)AND CL.ClientID <> 110 AND 1=1)) 	
						AND  (((@AccountType IS NOT NULL AND @AccountType <> 0 ) AND  ClientAccountTypeID = @AccountType)
							OR((@AccountType IS NULL OR @AccountType = 0 ) AND 1 = 1))
 		
		
	CREATE NONCLUSTERED INDEX ix_SelectionId ON #Temp_Employees(SelectionID) 
			IF  (@EmployeesStatus IS NOT NULL AND @EmployeesStatus > 1)
				BEGIN
				--	print 'EMP STATUS NOT 0'
					IF (@EmployeesStatus = 2)
						BEGIN
							IF (@OnlyTerminated <= 0 AND @IncludeTerminated <= 0)
								BEGIN
									SET @cnt = @cnt + 1
									INSERT INTO #TempSelectionID
									SELECT SelectionID,@cnt FROM #Temp_Employees WHERE 
									 HiringStatusID = 2  
									 AND EmploymentProjectStatusMasterID IN (1) 	 										 
								END 
						END
					ELSE IF (@EmployeesStatus = 3)
						BEGIN
							SET @cnt = @cnt + 1
							INSERT INTO #TempSelectionID
							SELECT SelectionID,@cnt FROM #Temp_Employees WHERE 
							(CONVERT(DATETIME,EmploymentEndDate) < GETDATE() AND EmploymentProjectStatusMasterID = 3)
						END
					ELSE IF (@EmployeesStatus = 4)
						BEGIN
							SET @cnt = @cnt + 1
							INSERT INTO #TempSelectionID
							SELECT SelectionID,@cnt FROM #Temp_Employees WHERE 
							(CONVERT(DATETIME,EmploymentEndDate) <  GETDATE()  AND HiringStatusID=2 AND EmploymentProjectStatusMasterID = 1)
						END
				END
			ELSE 
				BEGIN
				--	PRINT 'Emp Status = 0'
					IF (@OnlyTerminated <= 0 and @IncludeTerminated <= 0)
						BEGIN
							SET @cnt = @cnt + 1
							INSERT INTO #TempSelectionID
							SELECT SelectionID,@cnt FROM #Temp_Employees WHERE 
								  EmploymentProjectStatusMasterID NOT IN (4,5,7,8)	------------Add by Sandip patel on 15/07/2016
								  AND   HiringStatusID = 2 ------------Comment by Sandip patel on 15072016 for remove Statusid  = 3 (Not Hired)
					 END
				END 	
			IF  (@OnlyTerminated = 1)
				BEGIN
					SET @cnt = @cnt + 1
					INSERT INTO #TempSelectionID
					SELECT SelectionID,@cnt FROM #Temp_Employees WHERE HiringStatusID = 2 AND EmploymentProjectStatusMasterID IN (4,5,7,8) -----------  EmploymentProjectStatusMasterID = 8 (means 8 = Terminated)
				END
			ELSE
				BEGIN
					IF @IncludeTerminated= 1
						BEGIN 
							IF (@EmployeesStatus <= 1) --- ALL Stage
								BEGIN
									SET @cnt = @cnt + 1
									INSERT INTO #TempSelectionID
									SELECT DISTINCT SelectionID,@cnt FROM #Temp_Employees WHERE HiringStatusID  = 2
									OR EmploymentProjectStatusMasterID IN (4,5,7,8)   -----------  EmploymentProjectStatusMasterID = 8 (means 8 = Terminated)
								END
							ELSE IF (@EmployeesStatus = 2 ) --- Current Stage
								BEGIN
									SET @cnt = @cnt + 1
									INSERT INTO #TempSelectionID
									SELECT DISTINCT SelectionID,@cnt FROM #Temp_Employees 
										WHERE (HiringStatusID  = 2 AND EmploymentProjectStatusMasterID = 1 ) 	
										OR EmploymentProjectStatusMasterID IN (4,5,7,8)    -----------  EmploymentProjectStatusMasterID = 8 (means 8 = Terminated)
								END
						END				
				END
			 
				
			--print 'after filter Client:'+ str(@cnt)
			IF(@ContractTypeID IS NOT NULL AND @ContractTypeID <> 0)
				BEGIN
				--	print  'Contract'
					SET @cnt = @cnt + 1
					INSERT INTO #TempSelectionID
					SELECT SelectionID,@cnt FROM #Temp_Employees WHERE ContractTypeID = @ContractTypeID					
				END
			--print 'after filter Contract :'+ str(@cnt)
			IF  (@CandidateID IS NOT NULL AND @CandidateID <> 0)
				BEGIN
				--	print  'Candidate'
					SET @cnt = @cnt + 1
					INSERT INTO #TempSelectionID
					SELECT SelectionID,@cnt FROM #Temp_Employees WHERE CandidateID = @CandidateID									
				END
			--print 'after filter Candidate :'+ str(@cnt)
			IF  (@RequirementID IS NOT NULL AND @RequirementID <> 0)
				BEGIN
				--	print  'Requirement'
					SET @cnt = @cnt + 1
					INSERT INTO #TempSelectionID
					SELECT SelectionID,@cnt FROM #Temp_Employees WHERE RequirementID = @RequirementID					
				END
			--print 'after filter Requirement :'+ str(@cnt)
			IF (@StartDate IS NOT NULL Or @StartDate<>'') AND (@EndDate IS NOT NULL or @EndDate<>'')
				BEGIN
					SET @cnt = @cnt + 1
					INSERT INTO #TempSelectionID
					SELECT SelectionID,@cnt FROM #Temp_Employees WHERE CONVERT(VARCHAR(6),EmploymentStartDate,12) <=  CONVERT(VARCHAR(6),CONVERT(DATE,@EndDate),12) 
					 AND CONVERT(VARCHAR(6),EmploymentEndDate,12) >= CONVERT(VARCHAR(6),CONVERT(DATE,@StartDate),12)					 
				END
		--print 'after filter StartDate and EndDate :'+ str(@cnt)
		
	;WITH CTE	
	AS
	(
		SELECT ROW_NUMBER() OVER(PARTITION BY SelectionID ORDER BY SelectionID) RN, SelectionID FROM #TempSelectionID
	)
	SELECT * INTO #TempSelectionIDtest FROM CTE WHERE rn=@cnt
    
	;WITH final AS (
		SELECT 	S.SelectionID
				,SS.ActionID
				,CM.CandidateID
				,ISNULL(nullif(FirstName,''),CM.Email)AS FirstName
				,CM.LastName
				,CM.Email				
				,RM.RequirementID
				,RM.RequirementCode
				,JTM.JobTitleText
				,CL.ClientID
				,CL.ClientName
				,OfferAcceptedStartDate=CONVERT(VARCHAR(12),OAM.OfferAcceptedStartDate,101)
				,OfferAcceptedEndDate = CONVERT(VARCHAR(12),ISNULL(enddate.EEDate,OAM.OfferAcceptedEndDate),101) 
				,OAM.OfferAcceptedID
				,OAM.ContractTypeID
				,EOTxn.EmploymentOATXNID
				,TotalRequired=(SELECT COUNT(0) FROM vw_ConsultantPendingDocument
					WHERE ClientID=cl.ClientID and ContractTypeID=oam.ContractTypeID )
				,UploadDoc=(SELECT COUNT(0) FROM vw_ConsultantPendingDocument
					WHERE ClientID=cl.ClientID AND ContractTypeID=oam.ContractTypeID
					and ClientDocumentOnContractID IN
					 (SELECT ISNULL(ClientDocumentOnContractID,0) FROM  ClientHiringDocument CHM WITH(NOLOCK)
						WHERE chm.EmploymentOATXNID=E.EmploymentOATXNID
					)) 
				,STUFF(
					(SELECT  '-**-' + vcd.DocumentName
					 FROM vw_ConsultantPendingDocument  vcd 
					 WHERE vcd.ContractTypeID=OAM.ContractTypeID
						AND vcd.ClientID=CL.ClientID
						AND vcd.ClientDocumentOnContractID NOT IN
					 (SELECT ISNULL(ClientDocumentOnContractID,0) 
						FROM  ClientHiringDocument CHM WITH(NOLOCK)
						WHERE chm.EmploymentOATXNID=E.EmploymentOATXNID
					) 
					FOR XML PATH ('')), 1, 0, '') AS 'PendingDocument'
				,Cl.ClientAccountTypeID		
				,EmploymentStartDate=CONVERT(VARCHAR(12),E.EmploymentStartDate,101)
				,EmploymentExpectedEndDate=CONVERT(VARCHAR(12),enddate.EEDate,101) 
				,E.EmploymentID
				FROM #TempSelectionIDtest C
				INNER JOIN Selection S WITH(NOLOCK)
					ON c.SelectionID=s.SelectionID				
				INNER JOIN SingleSelection SS WITH(NOLOCK)	
					ON S.SelectionID=SS.SelectionID
				INNER JOIN CandidateMaster CM WITH(NOLOCK)
					ON CM.CandidateID=S.CandidateID
				INNER JOIN RequirementMaster RM WITH(NOLOCK)
					ON S.RequirementID=RM.RequirementID
				INNER JOIN JobTitleMaster JTM WITH(NOLOCK)
					ON JTM.JobTitleID=RM.JobTitleID
				INNER JOIN ClientMaster CL WITH(NOLOCK)
					ON RM.ClientID=CL.ClientID
				INNER JOIN MultipleSelection MS WITH(NOLOCK)
					ON MS.SelectionID=S.SelectionID
				INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)
					ON OAT.MultipleSelectionID=MS.MultipleSelectionID
				INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK)
					ON OAM.OfferAcceptedID=OAT.OfferAcceptedID
				LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK)
					ON EOTxn.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID
				LEFT OUTER JOIN Employment E WITH(NOLOCK)
					ON EOTxn.EmploymentOATXNID=E.EmploymentOATXNID
				INNER JOIN EmploymentMaster EM WITH (NOLOCK) 
					 ON em.EmploymentMasterID=EOTxn.EmploymentMasterID
				LEFT OUTER JOIN (
							SELECT EmploymentOATXNID , MAX(EmploymentExpectedEndDate) AS EEDate
							 FROM EmploymentEnd ED WITH(NOLOCK) 
								WHERE ModifiedDate = (SELECT Max(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)
									WHERE ED.EmploymentOATXNID = ED1.EmploymentOATXNID GROUP BY ED1.EmploymentOATXNID)
								GROUP BY ED.EmploymentOATXNID 
					) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID
				WHERE EOTxn.EmploymentOATXNID is not null 					
				)
			

		
		SELECT *,COUNT(1)OVER() AS TotalCount
		FROM final 
			WHERE (TotalRequired-UploadDoc)>0		
			ORDER BY OfferAcceptedStartDate DESC 				
			OFFSET @firstRecord ROWS
			FETCH NEXT @PAGESIZE ROWS ONLY OPTION (RECOMPILE);
	
		DROP TABLE #Temp_Employees  
		DROP TABLE #TempSelectionID  
		DROP TABLE #TempSelectionIDtest


	 
		SET NOCOUNT OFF
	END TRY       
	BEGIN CATCH
			EXEC uspErrorHandling 
	END CATCH;
END

GO

