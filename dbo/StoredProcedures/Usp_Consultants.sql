CREATE PROCEDURE [Usp_Consultants]
/*
	Author		:	Sandip and Haresh
	Created date:	24-Sept-2014
	Description :	Get Employee details...
 	Parameters	:	Exec [Usp_Consultants] 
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
	@OnlyEnrolled BIT=0		------------- Only 401K Enrolled 
	
AS       
BEGIN          
	BEGIN TRY
	SET NOCOUNT ON; 
		
		
	declare @cnt int = 0, @firstRecord int	
	SET @firstRecord = (@pageNo - 1) * @pageSize  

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
					EmploymentProjectStatusMasterID int,HiringStatusID int)

	INSERT INTO #Temp_Employees(SelectionID,CandidateID,RequirementID,ClientID,ContractTypeID,EmploymentStartDate,EmploymentEndDate,ClientAccountTypeID,
						EmploymentProjectStatusMasterID,HiringStatusID)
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
					FROM Selection S WITH(NOLOCK)
					inner join SingleSelection SS WITH(NOLOCK)					on S.SelectionID=SS.SelectionID
					inner join CandidateMaster CM WITH(NOLOCK)					on CM.CandidateID=S.CandidateID
					inner join RequirementMaster RM WITH(NOLOCK)					on S.RequirementID=RM.RequirementID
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
							SELECT EmploymentOATXNID , EmploymentExpectedEndDate AS EEDate
							 FROM EmploymentEnd ED WITH(NOLOCK) 
								where ModifiedDate = (Select Max(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)
															Where ED.EmploymentOATXNID = ED1.EmploymentOATXNID GROUP BY ED1.EmploymentOATXNID)
							--	Group by ED.EmploymentOATXNID 
							--SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,
							--	ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
							--	FROM EmploymentEnd  
                    
					) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID --and enddate.destrank = 1
					where SS.ActionID=7	and MS.ActionTaken=7  
						and (((@ClientID is not null and @ClientID <> 0 and @ClientID <> 110 )and CL.ClientID = @ClientID ) 
							OR
								((@ClientID is not null and @ClientID <> 0 and @ClientID = 110 )and CL.ClientID = @ClientID and (OAM.OfferAcceptedEndDate >= GETDATE() OR OAM.OfferAcceptedEndDate is null )) 
							OR
						((@ClientID is null or @ClientID = 0)and CL.ClientID <> 110 and 1=1)) 	
						and  (((@AccountType is not null and @AccountType <> 0 ) and  ClientAccountTypeID = @AccountType)
							OR((@AccountType is null or @AccountType = 0 ) and 1 = 1))
 						  AND ( (@OnlyEnrolled = 0 AND 1=1)
								OR (@OnlyEnrolled > 0 AND exists (SELECT 1 FROM CandidateFlag CF WITH(NOLOCK) 
					where cf.FlagID=6 AND cf.CandidateID = s.CandidateID ))
						  )
		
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
									 and EmploymentProjectStatusMasterID in (1) 	 
										 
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
										where (HiringStatusID  = 2 and EmploymentProjectStatusMasterID = 1 ) 	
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
		
	;WITH CTE	
	AS
	(
		Select ROW_NUMBER() over(Partition by SelectionID order by SelectionID) RN, SelectionID from #TempSelectionID
	)
	select * into #TempSelectionIDtest from CTE where rn=@cnt
    --select COUNT(1) from #TempSelectionIDtest
	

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
				,ISNULL(convert(varchar(12),E.BillRate) +'/'+PRM.PayRateTypeText,'0.00/Hourly') as 'BillRateFromClient'
				,ISNULL(convert(varchar(12),E.PayRate) +'/'+PRM.PayRateTypeText,'0.00/Hourly') as 'PayRateToCandidate'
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
				,ISNULL(GM.GenderText,'--') AS GenderText -- Added by Shailesh D for Export
				,ISNULL(HRM.HumanRaceText,'--') AS HumanRaceText -- Added by Shailesh D for Export
				,isnull(cast((DATEDIFF(m, convert(varchar(12),E.EmploymentStartDate,101), GETDATE())/12) as varchar),0) + ' Y & ' + 
				isnull(cast((DATEDIFF(m, convert(varchar(12),E.EmploymentStartDate,101), GETDATE())%12) as varchar),0) + ' M' as Tenure	-- Added by Nehal for Export	
				,VM.VisaName
				,CV.VisaExpiryDate
				,ISNULL(CV.VisaNote,'-') AS VisaNote
				,CandidateFlag = ISNULL((Select top 1 FM.FlagName from CandidateFlag f WITH(NOLOCK) INNER JOIN FlagMaster FM WITH(NOLOCK) ON FM.FlagID = F.FlagID Where f.CandidateID = CM.CandidateID and f.FlagID = 19),'-')
				,CandidatePortal = ISNULL((Select top 1 PNM.PortalNameText from CandidatePortal CPL WITH(NOLOCK) INNER JOIN PortalNameMaster PNM WITH(NOLOCK) ON pnm.PortalNameID = CPL.PortalNameID  Where CPL.CandidateID = CM.CandidateID),'-')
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
				LEFT JOIN EmploymentSupervisorDetail ESD WITH(NOLOCK)				
						ON ESD .EmploymentOATXNID = EOTxn.EmploymentOATXNID
				inner join EmploymentMaster EM WITH (NOLOCK)  on em.EmploymentMasterID=EOTxn.EmploymentMasterID
				LEFT OUTER JOIN (
							SELECT EmploymentOATXNID , MAX(EmploymentExpectedEndDate)  AS EEDate
							 FROM EmploymentEnd ED WITH(NOLOCK) 
								where ModifiedDate = (Select Max(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)
															Where ED.EmploymentOATXNID = ED1.EmploymentOATXNID GROUP BY ED1.EmploymentOATXNID)
								Group by ED.EmploymentOATXNID 
					) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID
				Left outer join View_Candidate_Address vca WITH(NOLOCK)  on vca.CandidateID=cm.CandidateID
				
				left join RequirementLocation rl WITH (NOLOCK)  on rl.RequirementID=s.RequirementID
				left join AddressMaster ram WITH (NOLOCK)  on ram.AddressID=rl.AddressID
				left join ZIPCodeMaster rzm WITH (NOLOCK)  on rzm.ZIPCodeID=ram.ZIPCodeID
				left join CityMaster rcm WITH (NOLOCK)  on rcm.CityID=rzm.CityID

				inner join CategoryMaster CatM WITH (NOLOCK) on CatM.CategoryID = RM.CategoryID -- Added by Nehal for Export

				left join HumanRaceMaster HRM WITH (NOLOCK)  on HRM.HumanRaceID=E.HumanRaceID	-- Added by Shailesh D for Export			
				left join GenderMaster GM WITH (NOLOCK)  on GM.GenderID=E.GenderID				-- Added by Shailesh D for Export
				Left Join CandidateVisa CV WITH (NOLOCK) ON CV.CandidateID = CM.CandidateID
				Left Join VisaMaster VM WITH (NOLOCK) ON VM.VisaID = CV.VisaID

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

