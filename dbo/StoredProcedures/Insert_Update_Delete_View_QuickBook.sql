--Change for test - TFS
CREATE PROCEDURE [Insert_Update_Delete_View_QuickBook] (
	@Flag int,
	@QB_Employee_Id nvarchar(50)=null,
	@QB_Is_Active bit=null,
	@QB_Email nvarchar(100)=null,
	@QB_SSN nvarchar(50)=null,
	@QB_Employee_Type nvarchar(100)=null,
	@QB_Hire_Date datetime=null,
	@QB_Release_Date datetime=null,
	@QB_Payment_Period nvarchar(100)=null,
	@QB_Creation_Date datetime=null,
	@QB_Modification_Date datetime=null,
	@User_Id int=0,
	@Company_Id int=null,
	@Log_Description nvarchar(4000)=null,
	@QB_Employee_Name nvarchar(50)=null,
	@QB_Employee_FirstName nvarchar(50)=null,
	@QB_Employee_MiddleName nvarchar(50)=null,
	@QB_Employee_LastName nvarchar(50)=null,
	@HRTP_Employee_Id nvarchar(50)=null,
	@QB_Timesheet_Id nvarchar(50)=null,
	@QB_Txn_Number nvarchar(50)=null,
	@QB_Txn_Date datetime=null,
	@QB_Customer_Id nvarchar(50)=null,
	@QB_ItemService_Id nvarchar(50)=null,
	@QB_Total_Minutes int=0,
	@QB_Class_Id nvarchar(50)=null,
	@QB_PayRollItemWage_Id nvarchar(50)=null,
	@Is_Billable bit=0,
	@Is_Billed bit=0,
	@Candidate_Id nvarchar(50)=null, 
	@Client_ID int = 0,
	@Selection_ID int =0,
	@Req_ID int = 0,
	@Hire_date datetime = null,
	@Release_Date datetime = null,
	@Bill_Rate numeric(18,2) = 0,
	@Pay_Rate numeric(18,2) = 0,
	@QB_Employee_Email varchar(500) = NULL
	,@StartDate datetime = NULL  
	,@EndDate datetime = NULL	
	)
WITH RECOMPILE
AS

Declare @Error int

--Begin Transaction
Set NoCount On
Begin
	If @Flag=1 --Insert a New QuickBook Employee
		Begin
				--We do not need to Generate Even/Odd ID Here for this Table because Records are imported from QuickBook to this Table

				Insert Into QuickBookEmployeeMaster 
				(
					QB_Employee_Id,
					--Company_Id,
					QB_Employee_Name,
					QB_Employee_FirstName,
					QB_Employee_MiddleName,
					QB_Employee_LastName,
					QB_Is_Active,
					QB_SSN,
					QB_Email,
					QB_Employee_Type,
					QB_Hire_Date,
					QB_Release_Date,
					QB_Payment_Period,
					QB_Creation_Date,
					QB_Modification_Date
				)
				Values
				(
					@QB_Employee_Id,
				--	@Company_Id,
					@QB_Employee_Name,
					@QB_Employee_FirstName,
					@QB_Employee_MiddleName,
					@QB_Employee_LastName,
					@QB_Is_Active,
					@QB_SSN,
					@QB_Email,
					@QB_Employee_Type,
					@QB_Hire_Date,
					@QB_Release_Date,
					@QB_Payment_Period,
					@QB_Creation_Date,
					@QB_Modification_Date
				)	

				Set @Error = @@Error
				If @Error <> 0 Goto ErrorHandler

				--Set @Log_Description = 'New QB Employee : ' +  @QB_Employee_Id +  ' Added.'
				--Exec Insert_Update_Delete_Log_History 1,'HRTPAccounting',@Log_Description,@User_Id,@Company_Id
			--	Commit Transaction
		End
	Else If @Flag=2 --Update QuickBook Employee Data
		Begin
		IF (@QB_Employee_Type='')
		BEGIN
				Update 
									QuickBookEmployeeMaster 
				Set
									QB_Is_Active = @QB_Is_Active,
									QB_Employee_Name = @QB_Employee_Name,
									QB_Employee_FirstName = @QB_Employee_FirstName,
									QB_Employee_MiddleName = @QB_Employee_MiddleName,
									QB_Employee_LastName = @QB_Employee_LastName,
									QB_SSN = @QB_SSN, 
									QB_Email = @QB_Email,
									QB_Employee_Type = @QB_Employee_Type,
									QB_Hire_Date = @QB_Hire_Date,
									QB_Release_Date = @QB_Release_Date,
									QB_Payment_Period = @QB_Payment_Period,
									QB_Creation_Date = @QB_Creation_Date,
									QB_Modification_Date = @QB_Modification_Date
				Where
									QB_Employee_Id = @QB_Employee_Id --And Company_Id = @Company_Id
		END
		ELSE
		BEGIN
			Update 
									QuickBookEmployeeMaster 
				Set
									QB_Is_Active = @QB_Is_Active,
									QB_Employee_Name = @QB_Employee_Name,
									QB_Employee_FirstName = @QB_Employee_FirstName,
									QB_Employee_MiddleName = @QB_Employee_MiddleName,
									QB_Employee_LastName = @QB_Employee_LastName,
									QB_SSN = @QB_SSN, 
									QB_Email = @QB_Email,
									QB_Employee_Type = @QB_Employee_Type,
									QB_Hire_Date = @QB_Hire_Date,
									QB_Release_Date = @QB_Release_Date,
									QB_Payment_Period = @QB_Payment_Period,
									QB_Creation_Date = @QB_Creation_Date,
									QB_Modification_Date = @QB_Modification_Date
				Where
									QB_Employee_Id = @QB_Employee_Id --And Company_Id = @Company_Id --AND QB_Employee_FirstName=@QB_Employee_FirstName
		END

				--Set @Log_Description = 'QB Employee : ' +  @QB_Employee_Id +  ' Updated.'
				--Exec Insert_Update_Delete_Log_History 1,'HRTPAccounting',@Log_Description,@User_Id,@Company_Id					
				--Commit Transaction
		End
	Else If @Flag=3
		Begin
		IF (@QB_Employee_Type='')
		BEGIN
				Select * From QuickBookEmployeeMaster  Where QB_Employee_Id = @QB_Employee_Id --And Company_Id = @Company_Id
			--	Rollback Transaction
		END
		ELSE
		BEGIN
			Select * From QuickBookEmployeeMaster  Where QB_Employee_Id = @QB_Employee_Id --And Company_Id = @Company_Id --AND QB_Employee_FirstName=@QB_Employee_FirstName
			--Rollback Transaction
		END
		End
	Else If @Flag=4
		Begin
				Select * From EmploymentMaster  Where QB_Employee_Id = @QB_Employee_Id --And Company_Id = @Company_Id
				Select * From EmploymentMaster  Where QB_Employee_Id = @QB_Employee_Id --And EmploymentMasterID= @HRTP_Employee_Id --And Company_Id = @Company_Id
			--	Rollback Transaction
		End
	--Else If @Flag=5
	--	Begin
	--			Select 
	--							ED.Employee_Id, MC.First_Name + ' ' + MC.Middle_Name + ' ' + MC.Last_Name As Name, MC.Email1 as Email
	--			From
	--							Trn_Candidate_Employment_Dtl As ED WITH (NOLOCK)
	--							Inner Join Trn_Candidate_Selection As CS WITH (NOLOCK) ON (CS.Selection_Id = ED.Selection_Id)
	--							Inner Join Mst_Candidate As MC WITH (NOLOCK) ON (MC.Candidate_Id = CS.Candidate_Id)
	--			Where	
	--							MC.Company_Id = @Company_Id 
	--						--	And ED.Employee_Id Not In (Select HRTP_Employee_Id From EmploymentMaster Where Company_Id = @Company_Id And QB_Employee_Id <> @QB_Employee_Id)
	--			Order By
	--							MC.First_Name, MC.Middle_Name, MC.Last_Name

	--			Rollback Transaction
	--	End
	--Else If @Flag=6
	--	Begin
	--			Select
	--							ED.Employee_Id, MC.First_Name + ' ' + MC.Middle_Name + ' ' + MC.Last_Name As Name,
	--							MC.First_Name, MC.Middle_Name, MC.Last_Name, MC.SSN, MC.Email1 As Email, ED.Employment_StartDate, 
	--							ED.Employment_EndDate, MR.Req_Id, MR.Req_Code, MC.Candidate_Id, CS.Selection_Id,
	--							ED.Creation_Date, ED.Modification_Date
	--			From
	--							Trn_Candidate_Employment_Dtl As ED WITH (NOLOCK)
	--							Inner Join Trn_Candidate_Selection As CS WITH (NOLOCK) ON (CS.Selection_Id = ED.Selection_Id)
	--							Inner Join Mst_Candidate As MC WITH (NOLOCK) ON (MC.Candidate_Id = CS.Candidate_Id)
	--							Inner Join Mst_Requirement As MR WITH (NOLOCK) ON (MR.Req_Id = CS.Req_Id)
	--			Where
	--							ED.Employee_Id = @HRTP_Employee_Id And MC.Company_Id = @Company_Id And MR.Company_Id = @Company_Id

	--			Rollback Transaction
	--	End
	Else If @Flag=7 --Insert a Mapping
		Begin
				--We do not need to Generate Even/Odd ID Here
			if exists(select 1 from EmploymentMaster  where QB_Employee_Id=@QB_Employee_Id --and HRTP_Employee_Id=@HRTP_Employee_Id and Company_Id=@Company_Id
					)
				Begin
				--Rollback Transaction
				return
				End
			Else
				Begin
							Declare @CandidateID int
							
							Select @candidateId=[CandidateID] from [dbo].[CandidateMaster]
							where email=@QB_Email or SSN=@QB_SSN

							update [dbo].[EmploymentMaster]
							 set [QB_Employee_Id]=@QB_Employee_Id where [CandidateID]=@candidateId
								--Insert Into EmploymentMaster
								--(
								--	QB_Employee_Id
								--	--,EmploymentMasterID
								--	--HRTP_Employee_Id,
								--	--Company_Id
								--)
								--Values
								--(
								--	@QB_Employee_Id
								----	,@HRTP_Employee_Id
								--	--@Company_Id
								--)	

								Set @Error = @@Error
								If @Error <> 0 Goto ErrorHandler

								--Set @Log_Description = 'New Employee Mapping (QB Employee ID : ' +  @QB_Employee_Id +  ' & HRTPEmployee ID : ' + @HRTP_Employee_Id + ') Added.'
								--Exec Insert_Update_Delete_Log_History 1,'HRTPAccounting',@Log_Description,@User_Id,@Company_Id

								--Update Mst_Candidate set DOE = @QB_Hire_date,DOT = @QB_Release_date,Employee = 1 where Candidate_ID = (Select Candidate_Id from Trn_Candidate_Selection where Selection_ID = (Select Selection_Id from Trn_Candidate_Employment_Dtl where Employee_Id = @HRTP_Employee_Id))
								--Commit Transaction
					End
			End
	--Else If @Flag=8 --Update Mapping
	--	Begin
	--			--Update 
	--			--					EmploymentMaster
	--			--Set
	--			--					EmploymentMasterID = @HRTP_Employee_Id
	--			--Where
	--			--					QB_Employee_Id = @QB_Employee_Id --And Company_Id = @Company_Id

	--			--Set @Log_Description = 'New Employee Mapping (QB Employee ID : ' +  @QB_Employee_Id +  ' & HRTPEmployee ID : ' + @HRTP_Employee_Id + ') Updated.'
	--			--Exec Insert_Update_Delete_Log_History 1,'HRTPAccounting',@Log_Description,@User_Id,@Company_Id					

	--			--Update Mst_Candidate set DOE = @QB_Hire_date,DOT = @QB_Release_date,Employee = 1 where Candidate_ID = (Select Candidate_Id from Trn_Candidate_Selection where Selection_ID = (Select Selection_Id from Trn_Candidate_Employment_Dtl where Employee_Id = @HRTP_Employee_Id))

	--			--Commit Transaction
	--	End
	Else If @Flag=9
		Begin
				Select * From EmploymentMaster Where QB_Employee_Id = @QB_Employee_Id --And Company_Id = @Company_Id
				--Rollback Transaction
		End
	Else If @Flag=10 --Insert a New QuickBook Timesheet
		Begin
				--We do not need to Generate Even/Odd ID Here for this Table because Records are imported from QuickBook to this Table
				If exists(select 1 from dbo.QuickBookEmployeeMaster   where QB_Employee_Id=@QB_Employee_Id )
				begin
				if not exists(select 1 from dbo.QuickBookTimesheetMaster  where QB_Employee_Id=@QB_Employee_Id and QB_Timesheet_Id=@QB_Timesheet_Id)	
				Begin
				Insert Into QuickBookTimesheetMaster 
				(
					QB_Timesheet_Id,
					QB_Employee_Id,
					--Company_Id,
					QB_Txn_Number,
					QB_Txn_Date,
					QB_Customer_Id,
					QB_ItemService_Id,
					QB_Total_Minutes,
					QB_Class_Id,
					QB_PayRollItemWage_Id,
					Is_Billable,
					Is_Billed,
					QB_Creation_Date,
					QB_Modification_Date,
					HRTP_Creation_Date,
					HRTP_Modification_Date
				)
				Values
				(
					@QB_Timesheet_Id,
					@QB_Employee_Id,
				--	@Company_Id,
					@QB_Txn_Number,
					@QB_Txn_Date,
					@QB_Customer_Id,
					@QB_ItemService_Id,
					@QB_Total_Minutes,
					@QB_Class_Id,
					@QB_PayRollItemWage_Id,
					@Is_Billable,
					@Is_Billed,
					@QB_Creation_Date,
					@QB_Modification_Date,
					GetDate(),
					GetDate()
				)	
				End	
				Else
					Begin
						select -1 -- No Employee
					--	rollback transaction
						return 
					End
				End
				Else
					Begin
						select -1 -- No Employee
						--rollback transaction
						return 
					End	
				
				Set @Error = @@Error
				If @Error <> 0 Goto ErrorHandler

--				Set @Log_Description = 'New QB Timesheet : ' +  @QB_Timesheet_Id +  ' Added.'
--				Exec Insert_Update_Delete_Log_History 1,'HRTPAccounting',@Log_Description,@User_Id,@Company_Id
			--	Commit Transaction
		End
	Else If @Flag=11 --Update QuickBook Timesheet Data
		Begin
				Update 
									QuickBookTimesheetMaster 
				Set
									QB_Employee_Id = @QB_Employee_Id,
									QB_Txn_Number = @QB_Txn_Number,
									QB_Txn_Date = @QB_Txn_Date,
									QB_Customer_Id = @QB_Customer_Id,
									QB_ItemService_Id = @QB_ItemService_Id,
									QB_Total_Minutes = @QB_Total_Minutes,
									QB_Class_Id = @QB_Class_Id,
									QB_PayRollItemWage_Id = @QB_PayRollItemWage_Id,
									Is_Billable = @Is_Billable,
									Is_Billed = @Is_Billed,
									QB_Creation_Date = @QB_Creation_Date,
									QB_Modification_Date = @QB_Modification_Date,
									HRTP_Modification_Date = GetDate()
				Where
									QB_Timesheet_Id = @QB_Timesheet_Id --And Company_Id = @Company_Id

				--Set @Log_Description = 'QB Timesheet : ' +  @QB_Timesheet_Id +  ' Updated.'
				--Exec Insert_Update_Delete_Log_History 1,'HRTPAccounting',@Log_Description,@User_Id,@Company_Id					
				--Commit Transaction
		End

	Else If @Flag = 12  
		BEGIN
			Select EmploymentMasterID as Employee_ID 
			from dbo.EmploymentMaster where CandidateID in (Select CandidateID from CandidateMaster where 
			(LOWER(CandidateMaster.FirstName) = LOWER(@QB_Employee_FirstName) and LOWER(CandidateMaster.LastName) = LOWER(@QB_Employee_LastName)  )
			or LOWER(CandidateMaster.Email) = LOWER(@QB_Employee_Email) or candidatemaster.SSN=@QB_SSN)
			
		
			--Select Trn_Candidate_Employment_Dtl.Employee_Id as Employee_ID 
			--from Trn_Candidate_Employment_Dtl  WITH (NOLOCK)
			--Left Outer Join Trn_Candidate_Selection  WITH (NOLOCK)
			--on  Trn_Candidate_Employment_Dtl.Selection_Id = Trn_Candidate_Selection.Selection_Id 
			--Left Outer Join Mst_Candidate WITH (NOLOCK) 
			--on Trn_Candidate_Selection.candidate_Id = Mst_Candidate.Candidate_Id 
			--where (LOWER(Mst_Candidate.First_Name) = LOWER(@QB_Employee_FirstName) and LOWER(Mst_Candidate.Last_Name) = LOWER(@QB_Employee_LastName) and Mst_Candidate.Company_Id = @Company_ID) or LOWER(Mst_Candidate.Email1) = LOWER(@QB_Employee_Email) or LOWER(Mst_Candidate.Email2) = LOWER(@QB_Employee_Email)
			--Rollback Transaction
		END
	--Else If @Flag=13 
	--	Begin
	--		SELECT		Convert(varchar(10),QuickBookTimesheetMaster .QB_Txn_Date,1) QB_Txn_Date, 
	--					CASE QuickBookTimesheetMaster .QB_Total_Minutes
	--					WHEN NULL THEN '0'
	--					ELSE CAST (CAST((QB_Total_Minutes/60) as VARCHAR)+
	--					CAST (':'as varchar)+ CAST((QB_Total_Minutes-((QB_Total_Minutes/60)*60)) as varchar) as varchar)
	--					END QB_Total_Minutes, 
	--					QuickBookTimesheetMaster .Is_Billable, 
	--					QuickBookTimesheetMaster .Is_Billed, Trn_Candidate_Selection.Candidate_Id
	--		FROM        EmploymentMaster LEFT OUTER JOIN
	--					Trn_Candidate_Employment_Dtl ON 
	--					EmploymentMaster.HRTP_Employee_Id = Trn_Candidate_Employment_Dtl.Employee_Id LEFT OUTER JOIN
	--					Trn_Candidate_Selection ON Trn_Candidate_Employment_Dtl.Selection_Id = Trn_Candidate_Selection.Selection_ID LEFT OUTER JOIN
	--					QuickBookTimesheetMaster ON EmploymentMaster.QB_Employee_Id = QuickBookTimesheetMaster .QB_Employee_Id 
	--					Where Trn_Candidate_Selection.Candidate_Id = @Candidate_Id Order BY QuickBookTimesheetMaster .QB_Txn_Date Desc
		
	--		-- 2nd Query To Display Candidate Name -- 1
	--		Select		(First_Name+Last_Name) AS Candidate_Name FROM Mst_Candidate WITH (NOLOCK) WHERE Candidate_Id = @Candidate_Id
	--					Rollback Transaction
	--	End
--	Else If @Flag = 14
--		Begin
--				Select
--								ED.Employee_Id, MC.First_Name + ' ' + MC.Middle_Name + ' ' + MC.Last_Name As Name, MC.Email1 as Email
--				From
--								Trn_Candidate_Employment_Dtl As ED WITH (NOLOCK)
--								Inner Join Trn_Candidate_Selection As CS WITH (NOLOCK) ON (CS.Selection_Id = ED.Selection_Id)
--								Inner Join Mst_Candidate As MC WITH (NOLOCK) ON (MC.Candidate_Id = CS.Candidate_Id)
--				Where	
--								MC.Company_Id = @Company_Id								
--				Order By
--								MC.First_Name, MC.Middle_Name, MC.Last_Name

--				Rollback Transaction
--		End
	
--	Else IF @Flag = 15
--		Begin
--			Insert into Trn_Ignore_QB_Emp (QB_Employee_ID) Values (@QB_Employee_ID)
--			Commit Transaction
--		End
	Else IF @Flag = 16
		Begin
			Select QB_Employee_ID from Trn_Ignore_QB_Emp where QB_Employee_ID = @QB_Employee_ID
			--Rollback Transaction
		End
--	ELSE IF @FLag = 17
--		Begin
--			--Select Distinct Candidate_ID,First_Name + ' ' + Last_Name as Name,FIrst_name,Last_Name from Mst_Candidate where Candidate_ID not in (Select Candidate_ID from Trn_Candidate_Selection where Selection_ID in (Select Selection_ID from Trn_Candidate_Employment_Dtl)) and First_Name <> '' and Last_Name <> '' Order By Name	

--SELECT     Mst_Candidate.Candidate_ID,Mst_Candidate.First_Name + ' ' + Mst_Candidate.Last_Name as Name, Mst_Candidate.First_Name, Mst_Candidate.Last_Name
--FROM         Mst_Candidate WITH (NOLOCK) INNER JOIN
--                      Trn_Candidate_Selection WITH (NOLOCK) ON Mst_Candidate.Candidate_ID = Trn_Candidate_Selection.Candidate_Id INNER JOIN
--                      Trn_Candidate_Employment_Dtl WITH (NOLOCK) ON Trn_Candidate_Selection.Selection_ID = Trn_Candidate_Employment_Dtl.Selection_Id
--                      where  Mst_Candidate.First_Name <> '' and Mst_Candidate.Last_Name <> '' 
--                      order by Name
--			Rollback Transaction
--		End
	Else IF @Flag = 18
		Begin
			Select distinct ClientID,ClientName from ClientMaster where IsActive = 1 Order By ClientName
			Rollback Transaction
		End
	Else If @Flag = 19
		Begin
			Select RequirementID,RequirementCode from RequirementMaster where ClientID = @Client_ID 
			and RequirementID in (select RequirementID from RequirementStatusTxn where  StatusID in (1,2,3,4,6))--1-Open,2-On Hold,3-Closed,4-Filled,6-Open/Slot Over
			Rollback Transaction
		End
		




--	Else If @Flag = 20
--		Begin

--			Declare @Sel_ID int
--			Set @Sel_ID = (Select Selection_ID from Trn_Candidate_Selection_Dtl where Selection_ID = (Select Selection_ID from Trn_candidate_Selection where Candidate_ID = @Candidate_ID and Req_ID = @Req_ID))
			

--			IF @Sel_ID is not null
--			BEGIN

--			Declare @Selection_Dtl_Id int
--			Exec  @Selection_Dtl_Id = GetMaxId 'Trn_Candidate_Selection_Dtl','Selection_Dtl_Id'
--			set  @Selection_Dtl_Id= dbo.GetMaxId_RIPL(@Selection_Dtl_Id)	

--			  Insert into Trn_candidate_Selection_Dtl
--			(
--				Selection_Dtl_Id,
--				Selection_ID,
--				Action_id,
--				--Action_Taken,
--				Action_Taken_Date,
--				Offer_Bill_Rate,
--				Offer_Candidate_PayRate,
--				Offer_Startdate,
--				Offer_Enddate,
--				Hiring_Status				
--			)
--			values    
--			(
--					@Selection_Dtl_Id,
--					@Sel_ID,
--					9,
--					--@Action_Taken,
--					getdate(),
--					@Bill_Rate,
--					@Pay_Rate,
--					@Hire_Date,
--					@Release_Date,
--					1					
--			)

--				Declare @Hiring_Dtl_Id int
--				Exec  @Hiring_Dtl_Id = GetMaxId 'Trn_Candidate_Hiring_Dtl','Hiring_Dtl_Id'
--				set  @Hiring_Dtl_Id= dbo.GetMaxId_RIPL(@Hiring_Dtl_Id)			
--				Insert into Trn_Candidate_Hiring_Dtl
--				(
--					Hiring_Dtl_Id,
--					Selection_Dtl_Id,
--					Hiring_Status					
--				)
--				values
--				(
--					@Hiring_Dtl_Id,
--					@Selection_Dtl_Id,
--					1
--				)
--				if @@Error <>0
--				begin
--					goto ErrorHandler
--				end

--				Declare @Employee_Id int
--				Exec  @Employee_Id = GetMaxId 'Trn_Candidate_Employment_Dtl','Employee_Id'
--				set  @Employee_Id= dbo.GetMaxId_RIPL(@Employee_Id)	
		
--				Insert into Trn_Candidate_Employment_Dtl
--				(
--					Employee_Id,
--					Selection_Id,
--					Employment_StartDate,
--					Employment_EndDate,
--					IsEmployed,
--					Creation_Date,
--					Modification_Date,
--					Created_By,
--					Modified_By,
--					BillRate,
--					PayRate
--				)
--				Values
--				(
--					@Employee_Id,
--					@Sel_ID,
--					@Hire_date,
--					@Release_Date,
--					1,
--					GetDate(),
--					GetDate(),
--					155,
--					155,
--					@Bill_Rate,
--					@Pay_Rate
--				)

--				Insert Into EmploymentMaster
--				(
--					QB_Employee_Id,
--					HRTP_Employee_Id,
--					Company_ID
--				)
--				Values
--				(
--					@QB_Employee_Id,
--					@HRTP_Employee_Id,
--					1
--				)	

--				Set @Error = @@Error
--				If @Error <> 0 Goto ErrorHandler

--				Set @Log_Description = 'New Employee Mapping (QB Employee ID : ' +  @QB_Employee_Id +  ' & HRTPEmployee ID : ' + str(@Employee_Id) + ') Added.'
--				Exec Insert_Update_Delete_Log_History 1,'HRTPAccounting',@Log_Description,@User_Id,1

--				Update Mst_Candidate set DOE = @Hire_date,DOT = @Release_date,Employee = 1 where Candidate_ID = (Select Candidate_Id from Trn_Candidate_Selection where Selection_ID = (Select Selection_Id from Trn_Candidate_Employment_Dtl where Employee_Id = @Employee_Id))
--				Commit Transaction

--			END
--			ELSE
--			BEGIN
--					Exec  @Selection_ID = GetMaxId 'Trn_Candidate_Selection','Selection_ID'
--					set  @Selection_ID= dbo.GetMaxId_RIPL(@Selection_ID)
				
--					Insert into Trn_candidate_Selection
--					(
--							Selection_ID ,
--							Req_Id,
--							User_ID,
--							Candidate_Id,
--							Action_ID,
--							--Selection_Type,
--							Selection_Date,
--							Potential_Date,
--							Submitted_Date
--					)
--					values
--					(
--							@Selection_ID ,
--							@Req_Id,
--							155,
--							@Candidate_Id,
--							9,
--							--@Selection_Type,
--							getdate(),
--							getdate(),
--							getdate()
--					)

--			Declare @Selection_Dtl_Id1 int
--			Exec  @Selection_Dtl_Id1 = GetMaxId 'Trn_Candidate_Selection_Dtl','Selection_Dtl_Id'
--			set  @Selection_Dtl_Id1 = dbo.GetMaxId_RIPL(@Selection_Dtl_Id1)	

--			  Insert into Trn_candidate_Selection_Dtl
--			(
--				Selection_Dtl_Id,
--				Selection_ID,
--				Action_id,
--				--Action_Taken,
--				Action_Taken_Date,
--				Offer_Bill_Rate,
--				Offer_Candidate_PayRate,
--				Offer_Startdate,
--				Offer_Enddate,
--				Hiring_Status				
--			)
--			values    
--			(
--					@Selection_Dtl_Id1,
--					@Selection_ID,
--					9,
--					--@Action_Taken,
--					getdate(),
--					@Bill_Rate,
--					@Pay_Rate,
--					@Hire_Date,
--					@Release_Date,
--					1
					
--			)

--				Declare @Hiring_Dtl_Id1 int
--				Exec  @Hiring_Dtl_Id1 = GetMaxId 'Trn_Candidate_Hiring_Dtl','Hiring_Dtl_Id'
--				set  @Hiring_Dtl_Id1= dbo.GetMaxId_RIPL(@Hiring_Dtl_Id1)			
--				Insert into Trn_Candidate_Hiring_Dtl
--				(
--					Hiring_Dtl_Id,
--					Selection_Dtl_Id,
--					Hiring_Status					
--				)
--				values
--				(
--					@Hiring_Dtl_Id1,
--					@Selection_Dtl_Id1,
--					1
--				)
--				if @@Error <>0
--				begin
--					goto ErrorHandler
--				end

--				Declare @Employee_Id1 int
--				Exec  @Employee_Id1 = GetMaxId 'Trn_Candidate_Employment_Dtl','Employee_Id'
--				set  @Employee_Id1= dbo.GetMaxId_RIPL(@Employee_Id1)	
		
--				Insert into Trn_Candidate_Employment_Dtl
--				(
--					Employee_Id,
--					Selection_Id,
--					Employment_StartDate,
--					Employment_EndDate,
--					IsEmployed,
--					Creation_Date,
--					Modification_Date,
--					Created_By,
--					Modified_By,
--					BillRate,
--					PayRate
--				)
--				Values
--				(
--					@Employee_Id1,
--					@Selection_Id,
--					@Hire_date,
--					@Release_Date,
--					1,
--					GetDate(),
--					GetDate(),
--					155,
--					155,
--					@Bill_Rate,
--					@Pay_Rate
--				)

--				Insert Into EmploymentMaster
--				(
--					QB_Employee_Id,
--					HRTP_Employee_Id,
--					Company_ID
--				)
--				Values
--				(
--					@QB_Employee_Id,
--					@Employee_Id1,
--					1
--				)	

--				Set @Error = @@Error
--				If @Error <> 0 Goto ErrorHandler

--				Set @Log_Description = 'New Employee Mapping (QB Employee ID : ' +  @QB_Employee_Id +  ' & HRTPEmployee ID : ' + Str(@Employee_Id1) + ') Added.'
--				Exec Insert_Update_Delete_Log_History 1,'HRTPAccounting',@Log_Description,@User_Id,1

--				Update Mst_Candidate set DOE = @Hire_date,DOT = @Release_date,Employee = 1 where Candidate_ID = (Select Candidate_Id from Trn_Candidate_Selection where Selection_ID = (Select Selection_Id from Trn_Candidate_Employment_Dtl where Employee_Id = @Employee_Id1))
--				Commit Transaction

--			End
--		END		
--		Else If @Flag=21 -- By ketki on 07/18/2014
--		Begin
--			SELECT		str(sum(CAST(QB_Total_Minutes AS float))/60/30/8,6,2)
--						As QB_Total_Minutes					
--			FROM        EmploymentMaster LEFT OUTER JOIN
--						Trn_Candidate_Employment_Dtl ON 
--						EmploymentMaster.HRTP_Employee_Id = Trn_Candidate_Employment_Dtl.Employee_Id LEFT OUTER JOIN
--						--Trn_Candidate_Selection ON Trn_Candidate_Employment_Dtl.Selection_Id = Trn_Candidate_Selection.Selection_ID LEFT OUTER JOIN
--						QuickBookTimesheetMaster ON EmploymentMaster.QB_Employee_Id = QuickBookTimesheetMaster .QB_Employee_Id 
--						Where Trn_Candidate_Employment_Dtl.Employee_Id = @HRTP_Employee_Id
--						 and Convert(DateTime,QB_Txn_Date,101) >= Convert(DateTime,Employment_StartDate,101)
--						 And Convert(DateTime,QB_Txn_Date,101) <= Convert(DateTime,Employment_EndDate,101)
--						 --and Convert(DateTime,Employment_StartDate,101)>= '04/01/2014'
--						 and Convert(DateTime,QB_Txn_Date,101)>= '04/01/2014'
--						 and DATEDIFF(DAY, Employment_StartDate, GETDATE()) >=120
--						 and Convert(DateTime,QB_Txn_Date,101) >= Convert(DateTime,Employment_StartDate+ 120,101)
--						 --Order BY QuickBookTimesheetMaster .QB_Txn_Date Desc		
			
--			SELECT		str(sum(CAST(QB_Total_Minutes AS float))/60/30/8,6,2)
--						As QB_Total_Minutes					
--			FROM        EmploymentMaster LEFT OUTER JOIN
--						Trn_Candidate_Employment_Dtl ON 
--						EmploymentMaster.HRTP_Employee_Id = Trn_Candidate_Employment_Dtl.Employee_Id LEFT OUTER JOIN
--						--Trn_Candidate_Selection ON Trn_Candidate_Employment_Dtl.Selection_Id = Trn_Candidate_Selection.Selection_ID LEFT OUTER JOIN
--						QuickBookTimesheetMaster ON EmploymentMaster.QB_Employee_Id = QuickBookTimesheetMaster .QB_Employee_Id 
--						Where Trn_Candidate_Employment_Dtl.Employee_Id = @HRTP_Employee_Id
--						 and Convert(DateTime,QB_Txn_Date,101) >= Convert(DateTime,Employment_StartDate,101)
--						 And Convert(DateTime,QB_Txn_Date,101) <= Convert(DateTime,Employment_EndDate,101)
--						 --and Convert(DateTime,Employment_StartDate,101)>= '04/01/2014'
--						-- and Convert(DateTime,QB_Txn_Date,101)>= '04/01/2014'
--						 and DATEDIFF(DAY, Employment_StartDate, GETDATE()) >=90
--						 and Convert(DateTime,QB_Txn_Date,101) >= Convert(DateTime,Employment_StartDate+ 90,101)
			
			
--						Rollback Transaction
--		End
--		Else if @Flag=22
--		Begin
--			select @QB_Employee_Id=QB_Employee_Id from dbo.EmploymentMaster where HRTP_Employee_Id =@HRTP_Employee_Id
		
--			--Select str(sum(CAST(QB_Total_Minutes AS float))/60,6,2) 
--			--From  Trn_Candidate_Employment_Dtl as CED WITH (NOLOCK) 
--			--Left Outer Join EmploymentMaster as TQH WITH (NOLOCK) On (TQH.HRTP_Employee_Id = CED.Employee_Id)
--			--Left Outer Join QuickBookTimesheetMaster as MQT WITH (NOLOCK) On (MQT.QB_Employee_Id = TQH.QB_Employee_Id)
--			--where 
	
--			SELECT		Convert(varchar(10),QuickBookTimesheetMaster .QB_Txn_Date,1) QB_Txn_Date, 
--						CASE QuickBookTimesheetMaster .QB_Total_Minutes
--						WHEN NULL THEN '0'
--						ELSE str(CAST(QB_Total_Minutes AS float)/60,6,2) 
--						END QB_Total_Minutes, 
--						QuickBookTimesheetMaster .Is_Billable, 
--						QuickBookTimesheetMaster .Is_Billed, Trn_Candidate_Selection.Candidate_Id
--			FROM        EmploymentMaster LEFT OUTER JOIN
--						Trn_Candidate_Employment_Dtl ON 
--						EmploymentMaster.HRTP_Employee_Id = Trn_Candidate_Employment_Dtl.Employee_Id LEFT OUTER JOIN
--						Trn_Candidate_Selection ON Trn_Candidate_Employment_Dtl.Selection_Id = Trn_Candidate_Selection.Selection_ID LEFT OUTER JOIN
--						QuickBookTimesheetMaster ON EmploymentMaster.QB_Employee_Id = QuickBookTimesheetMaster .QB_Employee_Id 
--			Where QuickBookTimesheetMaster .QB_Employee_Id=@QB_Employee_Id
--			 and (Convert(DateTime,QB_Txn_Date,101) >= Convert(DateTime,@StartDate,101) and Convert(DateTime,QB_Txn_Date,101) >= Convert(DateTime,Trn_Candidate_Employment_Dtl.Employment_StartDate,101)
--			 And Convert(DateTime,QB_Txn_Date,101) <= Convert(DateTime,@EndDate,101)
--			 And Convert(DateTime,QB_Txn_Date,101) <= Convert(DateTime,Trn_Candidate_Employment_Dtl.Employment_EndDate,101))
--			Rollback Transaction
--		End
		
	set nocount off
End
ErrorHandler:
		If @@Error<>0
			Begin
			--	Rollback Transaction
				Return @@Error
			End

GO

