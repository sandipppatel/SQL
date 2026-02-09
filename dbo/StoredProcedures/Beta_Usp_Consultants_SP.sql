CREATE PROCEDURE [Beta_Usp_Consultants_SP]
/*
	Author		:	Vaibhavi Raval
	Created date:	19 Aug 2021
	Description :	Get Employee details...
	--Revised: Brijesh 26/09/2022, CAB 8418 - Replaced State with City in location filters
	 --Revised: Brijesh 11/21/2022, CAB 8619 - MADE CHANGES IN LOCATION FILTER
 	Parameters	:	Exec [Beta_Usp_Consultants_SP] 
 						@PageNo =1,
						@PageSize =2000,
						@CandidateID =0,
						@RequirementID =0,
						@ClientID =0,	
						@ContractTypeID =2,
						@StartDate =NULL,--'2021-01-01 00:00:00',
						@EndDate =NULL,--'2021-12-31 00:00:00',
						@EmployeesStatus =2,
						@OnlyTerminated =0,
						@IncludeTerminated =0,						
						@AccountType = 0,
						@DepartmentID =  0,
						@CostCenterNumber = NULL,
						@DepartmentName = NULL,
						@LocationName = NULL
*/
 --Declare
 	@PageNo INT = 1,
	@PageSize INT=20,
	@CandidateID int =0,
	@RequirementID int =0,
	@ClientID int = 0,	  -----------  RCI = 110 , Amway = 161, SANOFI = 115
	@ContractTypeID int =0,
	@StartDate varchar(20)=null,
	@EndDate varchar(20)=null,
	@EmployeesStatus int=0,			-----------  Employment Project Status
	@OnlyTerminated BIT=0,    ------------   Only Terminated 
	@IncludeTerminated BIT=0,		------------- Include Terminated
	@AccountType INT = 1,  ------  RCI or Talon
	@DepartmentID	  INT		   = 0,
	@CostCenterNumber VARCHAR(100) = NULL,
	@LocationID				 VARCHAR(500)  = '1',
	@FromEmployer BIT = 0,
	@InHouse BIT = 0,
	@DepartmentName			 VARCHAR(100)  = NULL,
	@LocationName			 VARCHAR(1000) = NULL,
	@RequirementCode		 VARCHAR(100) = NULL
AS       
BEGIN          
	BEGIN TRY
	SET NOCOUNT ON; 
		
		
	declare @cnt int = 0, @firstRecord int, @DeptID INT = 0, @CID INT = 0, @ClientIDs VARCHAR(1000) = NULL	
	SET @firstRecord = (@pageNo - 1) * @pageSize  
	 
	 IF @LocationID = 'null'
                OR @LocationID = '0'
                OR @LocationID = ''
                OR @LocationID = '1'
                 BEGIN
                     SET @LocationID = NULL;
                 END;
             DECLARE @tmpLocation TABLE(LocationID INT);
             IF(@LocationName IS NOT NULL)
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
             --               SELECT CityID
             --               FROM CityMaster WITH (NOLOCK);
             --    END;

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

				 IF @DepartmentName IS NOT NULL AND @DepartmentName <> ''
				BEGIN
					SET @DeptID = (SELECT DepartmentID FROM DepartmentMaster WITH(NOLOCK) WHERE DepartmentName = @DepartmentName)
				END

				IF @RequirementCode IS NOT NULL AND @RequirementCode <> ''
				BEGIN
					SELECT @RequirementID = RequirementID FROM RequirementMaster WITH(NOLOCK) WHERE RequirementCode = @RequirementCode
				END

	IF OBJECT_ID('tempdb..#Temp_Employees') IS NOT NULL
	BEGIN
		DROP TABLE #Temp_Employees
	END

	IF OBJECT_ID('tempdb..#TempSelectionID') IS NOT NULL
	BEGIN
		DROP TABLE #TempSelectionID 
	END

	Create TABLE #TempSelectionID (SelectionID int,cnt int )
	Create TABLE #Temp_Employees (SelectionID int,CandidateID int ,RequirementID int ,ClientID int ,ContractTypeID int,
					EmploymentStartDate datetime,EmploymentEndDate datetime,ClientAccountTypeID int,
					EmploymentProjectStatusMasterID int,HiringStatusID int, DepartmentID int, CostCenterNumber VARCHAR(1000))

	INSERT INTO #Temp_Employees(SelectionID,CandidateID,RequirementID,ClientID,ContractTypeID,EmploymentStartDate,EmploymentEndDate,ClientAccountTypeID,
						EmploymentProjectStatusMasterID,HiringStatusID,DepartmentID, CostCenterNumber)
		SELECT 		DISTINCT	S.SelectionID,
					CM.CandidateID,
					RM.RequirementID,
					CL.ClientID,
					OAM.ContractTypeID,
					E.EmploymentStartDate   ,
					EmploymentEndDate  = ISNULL(enddate.EEDate,OAM.OfferAcceptedEndDate)  
					,Cl.ClientAccountTypeID
					,EPSD.EmploymentProjectStatusMasterID
					,HSM.HiringStatusID
					,RM.DepartmentID
					,RM.CostCenterNumber
					FROM Selection S WITH(NOLOCK)
					inner join SingleSelection SS WITH(NOLOCK)					on S.SelectionID=SS.SelectionID
					inner join CandidateMaster CM WITH(NOLOCK)					on CM.CandidateID=S.CandidateID
					inner join RequirementMaster RM WITH(NOLOCK)					on S.RequirementID=RM.RequirementID
					INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
					inner join ClientMaster CL WITH(NOLOCK)							on RM.ClientID=CL.ClientID
					inner join MultipleSelection MS WITH(NOLOCK)					on MS.SelectionID=S.SelectionID
					inner join OfferAcceptedTXN OAT WITH(NOLOCK)					on OAT.MultipleSelectionID=MS.MultipleSelectionID
					inner join OfferAcceptedMaster OAM WITH(NOLOCK)					on OAM.OfferAcceptedID=OAT.OfferAcceptedID
					left outer join EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK)					on EOTxn.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID
					inner join HiringStatusMaster HSM WITH(NOLOCK)					on HSM.HiringStatusID=OAM.HiringStatusID
					LEFT JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)					ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID
					LEFT JOIN CandidateContactTxn CCTX WITH(NOLOCK)					on CCTX.CandidateID=CM.CandidateID --Change made by Nehal
					LEFT OUTER JOIN Employment E WITH(NOLOCK)					on EOTxn.EmploymentOATXNID=E.EmploymentOATXNID
					LEFT OUTER JOIN (
							--SELECT EmploymentOATXNID , MAX(EmploymentExpectedEndDate)  AS EEDate
							-- FROM EmploymentEnd ED WITH(NOLOCK) 
							--	where ModifiedDate = (Select Max(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)
							--								Where ED.EmploymentOATXNID = ED1.EmploymentOATXNID GROUP BY ED1.EmploymentOATXNID)
							--	Group by ED.EmploymentOATXNID 
							SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,
								ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
								FROM EmploymentEnd  
                    
					) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID and enddate.destrank = 1
					where SS.ActionID=7	and MS.ActionTaken=7  
						AND ((@InHouse =1 AND CL.ClientID = 110 ) OR
				 (((@Inhouse=0 AND @CID <> 0 AND @CID <> 110 )AND CL.ClientID = @CID ) 
					OR
						((@Inhouse=0 AND @CID <> 0 AND @CID = 110 )AND CL.ClientID = @CID)  -- AND (OAM.OfferAcceptedEndDate >= GETDATE() OR OAM.OfferAcceptedEndDate IS NULL ) 
					OR
				((@Inhouse=0 AND @CID = 0)AND CL.ClientID <> 110 AND 1=1)))
				 AND (((@CID IS NULL
                         OR @CID = 0) AND RM.ClientID <> 110
                        AND (@ClientIDs IS NOT NULL AND @ClientIDs <> '' AND RM.ClientID IN
							(
								SELECT Data
								FROM dbo.Split(@ClientIDs, ',')
							)))
                       OR ((@CID IS NOT NULL
                            AND @CID > 0 AND @CID <> 110)
                           AND RM.ClientID = @CID))               
						and  (((@AccountType is not null and @AccountType <> 0 ) and  cl.ClientAccountTypeID = @AccountType)
							OR((@AccountType is null or @AccountType = 0 ) and 1 = 1))
							--AND RST.StatusID IN (1, 10)
							 
 		
		
	Create nonclustered index ix_SelectionId on #Temp_Employees(SelectionID) 
	--Include(CandidateID, RequirementID, ClientId, ContractTypeID, ClientAccountTypeID, EmploymentProjectStatusMasterID,HiringStatusID)
		
	--select * from #Temp_Employees -- where CandidateID = @CandidateID

			IF  (@EmployeesStatus IS NOT NULL AND @EmployeesStatus > 1)
				BEGIN
				--	print 'EMP STATUS NOT 0'
					IF (@EmployeesStatus = 2)
						BEGIN
							if (@OnlyTerminated <= 0 and @IncludeTerminated <= 0)
								BEGIN
									set @cnt = @cnt + 1
									Insert into #TempSelectionID
									Select SelectionID,@cnt from #Temp_Employees Where 
									 HiringStatusID = 2  
									 AND ((@FromEmployer = 1 AND EmploymentProjectStatusMasterID in (1,12)) OR (@FromEmployer = 0 AND EmploymentProjectStatusMasterID in (1,12))) 		 
										 
								END 
						END
					ELSE IF (@EmployeesStatus = 3)
						BEGIN
							set @cnt = @cnt + 1
							Insert into #TempSelectionID
							Select SelectionID,@cnt from #Temp_Employees Where 
							(CONVERT(Datetime,EmploymentEndDate) < GETDATE() AND EmploymentProjectStatusMasterID = 3)
						END
					ELSE IF (@EmployeesStatus = 4)
						BEGIN
							set @cnt = @cnt + 1
							Insert into #TempSelectionID
							Select SelectionID,@cnt from #Temp_Employees Where 
							(CONVERT(DateTime,EmploymentEndDate) <  GETDATE()  AND HiringStatusID=2 AND EmploymentProjectStatusMasterID = 1)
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
								  EmploymentProjectStatusMasterID not in (4,5,7,8)	------------Add by Sandip patel on 15/07/2016
								  AND   HiringStatusID = 2 ------------Comment by Sandip patel on 15072016 for remove Statusid  = 3 (Not Hired)
					 END
				END 
			

	--print 'AFTER FILTER ALL :'+ str(@cnt)
	--terminaterd part
			IF  (@OnlyTerminated = 1)
				BEGIN
					set @cnt = @cnt + 1
					Insert into #TempSelectionID
					Select SelectionID,@cnt from #Temp_Employees Where HiringStatusID = 2 and EmploymentProjectStatusMasterID in (4,5,7,8) -----------  EmploymentProjectStatusMasterID = 8 (means 8 = Terminated)
				END
			else
				BEGIN
					IF @IncludeTerminated= 1
						BEGIN 
							IF (@EmployeesStatus <= 1) --- ALL Stage
								BEGIN
									set @cnt = @cnt + 1
									Insert into #TempSelectionID
									Select distinct SelectionID,@cnt from #Temp_Employees where HiringStatusID  = 2
									or EmploymentProjectStatusMasterID in (4,5,7,8)   -----------  EmploymentProjectStatusMasterID = 8 (means 8 = Terminated)
								END
							ELSE IF (@EmployeesStatus = 2 ) --- Current Stage
								BEGIN
									set @cnt = @cnt + 1
									Insert into #TempSelectionID
									Select distinct SelectionID,@cnt from #Temp_Employees 
										where (HiringStatusID  = 2 and ((@FromEmployer = 1 AND EmploymentProjectStatusMasterID in (1,12)) OR (@FromEmployer = 0 AND EmploymentProjectStatusMasterID in (1,2)))) 	
										OR EmploymentProjectStatusMasterID in (4,5,7,8)    -----------  EmploymentProjectStatusMasterID = 8 (means 8 = Terminated)
								END
						END
				
				END
			 
				
			--print 'after filter Client:'+ str(@cnt)
			IF   (@ContractTypeID IS NOT NULL AND @ContractTypeID <> 0)
				BEGIN
				--	print  'Contract'
					SET @cnt = @cnt + 1
					INSERT INTO #TempSelectionID
					Select SelectionID,@cnt from #Temp_Employees Where ContractTypeID = @ContractTypeID					
				END
			--print 'after filter Contract :'+ str(@cnt)
			IF  (@CandidateID IS NOT NULL AND @CandidateID <> 0)
				BEGIN
				--	print  'Candidate'
					set @cnt = @cnt + 1
					Insert into #TempSelectionID
					Select SelectionID,@cnt from #Temp_Employees Where CandidateID = @CandidateID									
				END
			--print 'after filter Candidate :'+ str(@cnt)
			IF  (@RequirementID IS NOT NULL AND @RequirementID <> 0)
				BEGIN
				--	print  'Requirement'
					set @cnt = @cnt + 1
					Insert into #TempSelectionID
					Select SelectionID,@cnt from #Temp_Employees Where RequirementID = @RequirementID					
				END
			--print 'after filter Requirement :'+ str(@cnt)
			IF (@StartDate IS NOT NULL Or @StartDate<>'') AND (@EndDate IS NOT NULL or @EndDate<>'')
				BEGIN
					set @cnt = @cnt + 1
					Insert into #TempSelectionID
					Select SelectionID,@cnt from #Temp_Employees Where CONVERT(VARCHAR(6),EmploymentStartDate,12) <=  CONVERT(VARCHAR(6),convert(date,@EndDate),12) 
					 AND CONVERT(VARCHAR(6),EmploymentEndDate,12) >= CONVERT(VARCHAR(6),convert(date,@StartDate),12)					 
				END
		--print 'after filter StartDate and EndDate :'+ str(@cnt)		
			IF  (@DeptID IS NOT NULL AND @DeptID <> 0)
				BEGIN
				--	print  'Department'
					set @cnt = @cnt + 1
					Insert into #TempSelectionID
					Select SelectionID,@cnt from #Temp_Employees Where DepartmentID = @DeptID					
				END
				--print 'after filter Department :'+ str(@cnt)
				IF  (@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '')
				BEGIN
				--	print  'CostCenterNumber'
					set @cnt = @cnt + 1
					Insert into #TempSelectionID
					Select SelectionID,@cnt from #Temp_Employees Where CostCenterNumber = @CostCenterNumber					
				END
				--print 'after filter CostCenterNumber :'+ str(@cnt)
				--	print  'Location'
				IF  (@LocationName IS NOT NULL AND @LocationName <> '')
				BEGIN
					set @cnt = @cnt + 1
					Insert into #TempSelectionID
					Select SelectionID,@cnt from #Temp_Employees t
					LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = t.RequirementID
							 LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID
                            WHERE ((@LocationName IS NOT NULL
                  AND CONCAT(LTRIM(RTRIM(ReqLocation.City)),', ',LTRIM(RTRIM(ReqLocation.StateShortName)),' ', LTRIM(RTRIM(ReqLocation.CountryShortName))) IN
                  (
					SELECT  replace(Data,'!~!',',')
                    FROM dbo.Split(@LocationName, ',')
                  )) OR (@LocationName IS NULL AND 1 = 1));   
				END
				--print 'after filter Location :'+ str(@cnt)

	;WITH CTE	
	AS
	(
		Select ROW_NUMBER() over(Partition by SelectionID order by SelectionID) RN, SelectionID from #TempSelectionID
	)
	select * into #TempSelectionIDtest from CTE where rn=@cnt
    --select COUNT(1) from #TempSelectionIDtest
	
	IF @PageSize = 0
	BEGIN
		SET @PageSize = (SELECT COUNT(0) FROM #TempSelectionIDtest)
	END

	SELECT 		S.SelectionID
				,SS.ActionID
				,CM.CandidateID
				,CM.FirstName
				,CM.LastName
				,CM.Email
				,CASE WHEN HBDC.ApplicableSSN is null then CM.SSN else HBDC.ApplicableSSN END as SSN				
				,vca.StateShortName
				,vca.StateName
				,vca.CityName				
				,vca.ZIPCode
				--,coalesce(vca.CityName +',','')+ coalesce(vca.StateShortName +',','')   + isnull(vca.ZIPCode, '') AS [Address]
				,cm.Home
				,cm.Mobile
				,cm.Work
				,Concat(NULLIF(CONCAT(CM.Home,CHAR(44)),''), NULLIF(CONCAT(CM.Mobile,CHAR(44)),''), NULLIF(CONCAT(CM.Work,CHAR(44)),'')) as [ContactNumber] 
				,case when slc.SickCity is null
					then slc.SickState 
					else slc.SickCity
					end as SickLeaveActCityOrState
				,RM.RequirementID
				,RM.RequirementCode
				,JTM.JobTitleText
				,CL.ClientID
				,CL.ClientName
				,CCT.ClientContactName				
				,OfferAcceptedStartDate=convert(varchar(12),OAM.OfferAcceptedStartDate,101)
				,OfferAcceptedEndDate = convert(varchar(12),ISNULL(enddate.EEDate,OAM.OfferAcceptedEndDate),101) 
				,OAM.OfferAcceptedID
				,EOTxn.EmploymentOATXNID,
				STUFF(
				(SELECT  '-**-' + vcd.DocumentName
					 from vw_ConsultantPendingDocument  vcd 
					 where vcd.ContractTypeID=OAM.ContractTypeID
					 and vcd.ClientID=CL.ClientID
					 and vcd.ClientDocumentOnContractID not in
					 (select isnull(ClientDocumentOnContractID,0) from  ClientHiringDocument CHM WITH(NOLOCK)
						where chm.EmploymentOATXNID=E.EmploymentOATXNID
					) 
					FOR XML PATH ('')), 1, 0, '') as 'PendingDocument',
				Cl.ClientAccountTypeID		
				,AM.DisplayUserName as AccountManager
				,HiringManager=stuff(
				  (
					 select ',' + s.ClientHiringManagerName 
					 from ClientHiringManagerMaster s WITH(NOLOCK)
						inner join RequirementHiringManagerTxn  rhTxn WITH(NOLOCK) 
					 on rhTxn.ClientHiringManagerID=s.ClientHiringManagerID
					 where rhTxn.RequirementID=rm.RequirementID
					 FOR XML PATH ('')), 1, 1, '') 
				--,HiringManager.ClientHiringManagerID
				,case when ( DATEADD(day, 90, E.EmploymentStartDate)<=GETDATE()) then 1 else 0 end as IsEligibleHealthInsurance 
				
				--COUNT(0) Over()as TotalCount
				--,ISNULL(convert(varchar(12),RR.BillRateFromClient) +'/'+PRM.PayRateTypeText,'') as 'BillRateFromClient'
				--,ISNULL(convert(varchar(12),RR.PayRateToCandidate) +'/'+PRM.PayRateTypeText,'') as 'PayRateToCandidate'
				,ISNULL(convert(varchar(12),E.BillRate) +'/'+PRM.PayRateTypeText,'') as 'BillRateFromClient'
				,ISNULL(convert(varchar(12),E.PayRate) +'/'+PRM.PayRateTypeText,'') as 'PayRateToCandidate'
				,EmploymentStartDate=convert(varchar(12),E.EmploymentStartDate,101)
				,EmploymentExpectedEndDate=convert(varchar(12),enddate.EEDate,101) 
				,(select str(sum(CAST(QB_Total_Minutes AS float))/60/slc.DaysafterHours,6,2) from QuickBookTimesheetMaster QB where 
							Qb.QB_Employee_Id=EM.QB_Employee_Id
						and Convert(DateTime,QB_Txn_Date,101) >= Convert(DateTime,e.EmploymentStartDate,101)
						And Convert(DateTime,QB_Txn_Date,101) <= Convert(DateTime,enddate.EEDate,101)
						and Convert(DateTime,QB_Txn_Date,101)>= slc.SickleaveStartDate
						and DATEDIFF(DAY, e.EmploymentStartDate, GETDATE()) >=slc.SLAfterDaysOfEmployement
						and Convert(DateTime,QB_Txn_Date,101) >=Convert(DateTime,e.EmploymentStartDate + slc.SLAfterDaysOfEmployement,101)
				 ) as SickLeaveActTotalMinute,
				FlagID=(SELECT FlagID AS EEDate FROM CandidateFlag CF WITH(NOLOCK) 
					where cf.FlagID=6 AND cf.CandidateID=cm.CandidateID )  ---------- Eligible for 401K -------
				,ESD.SupervisorName
				,Count(1)Over() as TotalCount
				,DateOfBirth=case when 1900=datepart(year,cm.Birthdate) then CONVERT(varchar(5),cm.Birthdate,101) else  convert(varchar(12),cm.Birthdate,101)  end
				,E.EmploymentID		
				,CatM.CategoryName as RequirementCategory-- Added by Nehal for Export	
				,cast((DATEDIFF(m, convert(varchar(12),E.EmploymentStartDate,101), GETDATE())/12) as varchar) + ' Y & ' + 
				cast((DATEDIFF(m, convert(varchar(12),E.EmploymentStartDate,101), GETDATE())%12) as varchar) + ' M' as Tenure	-- Added by Nehal for Export	
				, (
                         SELECT 1
                         FROM candidateflag WITH (NOLOCK)
                         WHERE flagID = 2
                               AND CandidateID = S.CandidateID
                     ) AS IsSMS
				 , EPSM.EmploymentProjectStatusText
				 ,EPSM.EmploymentProjectStatusMasterID
				 ,RM.ClientJobCode,
				 TerminateCount = (Select Count(1) From ContractorTerminationRequest WITH (NOLOCK) Where EmploymentOATXNID = EOTxn.EmploymentOATXNID)
				FROM #TempSelectionIDtest C
				inner join Selection S WITH(NOLOCK) on c.SelectionID=s.SelectionID				
				inner join SingleSelection SS WITH(NOLOCK)	on S.SelectionID=SS.SelectionID
				inner join CandidateMaster CM WITH(NOLOCK)	on CM.CandidateID=S.CandidateID
				inner join RequirementMaster RM WITH(NOLOCK) on S.RequirementID=RM.RequirementID
				inner join JobTitleMaster JTM WITH(NOLOCK)	on JTM.JobTitleID=RM.JobTitleID
				inner join ClientMaster CL WITH(NOLOCK)		on RM.ClientID=CL.ClientID
				left outer join RequirementVMSManager RVM WITH(NOLOCK)			on RVM.RequirementID = RM.RequirementID
				left outer join RequirementUserTxn RUM WITH(NOLOCK)			on RUM .RequirementID = RM.RequirementID
				left outer join UserMaster AM WITH(NOLOCK)			on AM.UserID = RUM.AccountManager

				left outer join ClientContactTxn CCT WITH(NOLOCK)				on CCT.ClientContactTxnID = RVM.ClientContactTxnID
				inner join MultipleSelection MS WITH(NOLOCK)					on MS.SelectionID=S.SelectionID
				inner join OfferAcceptedTXN OAT WITH(NOLOCK)					on OAT.MultipleSelectionID=MS.MultipleSelectionID

				inner join OfferAcceptedMaster OAM WITH(NOLOCK)					on OAM.OfferAcceptedID=OAT.OfferAcceptedID
				LEFT JOIN HiringBackgroundAndDrugCheck HBDC WITH (NOLOCK) on HBDC.OfferAcceptedID = OAM.OfferAcceptedID
				left outer join EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK)					on EOTxn.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID
				left outer join Employment E WITH(NOLOCK)					on EOTxn.EmploymentOATXNID=E.EmploymentOATXNID
				Left Outer join PayRateTypeMaster PRM WITH(NOLOCK)		on PRM.PayRateTypeID = e.PayRateTypeID
				inner join HiringStatusMaster HSM WITH(NOLOCK)					on HSM.HiringStatusID=OAM.HiringStatusID
				LEFT JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)					ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID
				LEFT JOIN EmploymentProjectStatusMaster EPSM WITH(NOLOCK)			 ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID
				LEFT JOIN EmploymentSupervisorDetail ESD WITH(NOLOCK)				
						ON ESD .EmploymentOATXNID = EOTxn.EmploymentOATXNID
				inner join EmploymentMaster EM on em.EmploymentMasterID=EOTxn.EmploymentMasterID
				LEFT OUTER JOIN (
							SELECT EmploymentOATXNID , MAX(EmploymentExpectedEndDate)  AS EEDate
							 FROM EmploymentEnd ED WITH(NOLOCK) 
								where ModifiedDate = (Select Max(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)
															Where ED.EmploymentOATXNID = ED1.EmploymentOATXNID GROUP BY ED1.EmploymentOATXNID)
								Group by ED.EmploymentOATXNID 
					) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID
				Left outer join View_Candidate_Address vca WITH(NOLOCK)  on vca.CandidateID=cm.CandidateID
				
				left join RequirementLocation rl on rl.RequirementID=s.RequirementID
				left join AddressMaster ram on ram.AddressID=rl.AddressID
				left join ZIPCodeMaster rzm on rzm.ZIPCodeID=ram.ZIPCodeID
				left join CityMaster rcm on rcm.CityID=rzm.CityID

				inner join CategoryMaster CatM WITH (NOLOCK) on CatM.CategoryID = RM.CategoryID -- Added by Nehal for Export

				left outer join vw_SickLeaveAct slc on slc.StateID=(
					case when (select count(0) from vw_SickLeaveAct where CityID=rcm.CityID)=0 
						and (select count(0) from vw_SickLeaveAct where CityID=vca.CityID)=0 then
									rcm.StateID
							else 0
					end) or (slc.CityID=case when rcm.StateID=35 or vca.StateID=35 then
							35
						else 
							case when (select count(0) from vw_SickLeaveAct where CityID=rcm.CityID)=0 
								and (select count(0) from vw_SickLeaveAct where StateID=rcm.StateID)=0
								and vca.CityID=slc.CityID 
								then	
									vca.CityID
							else
								case when (select count(0) from vw_SickLeaveAct where CityID=vca.CityID)!=0 
										and  rcm.CityID<>slc.CityID then	
									case when (select count(0) from vw_SickLeaveAct where StateID=rcm.StateID)!=0
										and (select count(0) from vw_SickLeaveAct where StateID=vca.StateID)!=0 then 
											null
										else
											rcm.CityID							
										end
								else
									vca.CityID
								end
							end
						end)



			 where EOTxn.EmploymentOATXNID is not null 
			 
			 Order by OAM.OfferAcceptedStartDate DESC ---OAM.CreatedDate DESC--, OAM.ModifiedDate DESC
			OFFSET @firstRecord rows
			FETCH NEXT @PAGESIZE ROWS ONLY OPTION (RECOMPILE);
	
	
	

	

	drop table #Temp_Employees  
	drop table  #TempSelectionID  
	drop table  #TempSelectionIDtest

	 
	 SET NOCOUNT OFF
	END TRY       
	BEGIN CATCH
			EXEC uspErrorHandling 
	END CATCH;
END

GO

