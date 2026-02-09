
 CREATE PROCEDURE [Usp_SC_Get_TimesheetDetails]
  -- =============================================
  -- Author:		Suchit Khunt
  -- Create date: 23-04-2022
  -- Description:	Get timesheet details
 -- EXEC Usp_SC_Get_TimesheetDetails 22235
  -- EXEC Usp_SC_Get_TimesheetDetails 4641
  -- =============================================
  
  @TimesheetID AS INT = NULL
  AS
  BEGIN
  SET NOCOUNT ON;
  	BEGIN TRY  
  		SELECT TOP 1
  			TimesheetID = TS.QBTimesheetID,
  		    TS.EmploymentMasterID,
  		    TS.ClientID,
  		    WeekNo = QBTWeekNo,
  		    [Year] = QBTYear,
  		    CM.ClientName,
  		    EM.EmployeeName,
  		    TimesheetStatusText = 
  				CASE WHEN EXISTS
  					(
  					    SELECT 1
  					    FROM QBTimesheetWorkedHours QBTWH WITH (NOLOCK)
  					    WHERE QBTWH.QBTimesheetID = @TimesheetID
  					          AND EXISTS
  					    (
  					        SELECT 1
  					        FROM InvoiceDetail I WITH (NOLOCK)
  					        WHERE CHARINDEX(CONVERT( VARCHAR, QBTWH.QBTimesheetWorkedHoursID), I.QBTimesheetWorkedHoursID) > 0
  					    )
  					)
  				THEN 'Invoice' WHEN
  				     (
  				         SELECT 1
  				         FROM QBTimesheetApprovedTxn WITH (NOLOCK)
  				         WHERE QBTimesheetID = @TimesheetID
  				     ) > 0
  				THEN 'Approved' WHEN EXISTS
  				     (
  				         SELECT 1
  				         FROM QBTimesheetRejectTxn WITH (NOLOCK)
  				         WHERE QBTimesheetID = @TimesheetID
  				               AND IsReject = 1
  				     )
  				THEN 'Rejected' WHEN EXISTS
  				     (
  				         SELECT 1
  				         FROM QBTimesheet WITH (NOLOCK)
  				         WHERE QBTimesheetID = @TimesheetID
  				               AND IsSubmit = 1
  				     )
  				THEN 'Pending Approval' ELSE 'Not Submitted' END,
  			TimeSheetComment = 
  				CASE WHEN
  					(
  					    SELECT 1
  					    FROM QBTimesheetApprovedTxn WITH (NOLOCK)
  					    WHERE QBTimesheetID = @TimesheetID
  					) > 0
  		        THEN
  		             (
  		                 SELECT TOP 1 [Description]
  		                 FROM QBTimesheetApprovedTxn WITH (NOLOCK)
  		                 WHERE QBTimesheetID = @TimesheetID
  		                 ORDER BY QBTimesheetApprovedTxnID DESC
  		             )
  		        WHEN EXISTS
  		             (
  		                 SELECT 1
  		                 FROM QBTimesheetRejectTxn WITH (NOLOCK)
  		                 WHERE QBTimesheetID = @TimesheetID
  		                       AND IsReject = 1
  		             )
  		        THEN
  		             (
  		                 SELECT TOP 1 [Description]
  		                 FROM QBTimesheetRejectTxn WITH (NOLOCK)
  		                 WHERE QBTimesheetID = @TimesheetID
  		                 ORDER BY QBTimesheetRejectTxnID DESC
  		             )
  		        ELSE NULL END,                   
  			CostCenterNumber = CCN.CostCenterNumber,
  			EmployeeSID = CCN.EmployeeSID 
			,cand.Email as CandidateEmail
			,ISNULL(cand.FirstName,'')+ ' '+ISNULL(cand.LastName,'') as CandidateName
			,ApprovedDate = (SELECT CONVERT(VARCHAR, ApprovedDate, 100) FROM QBTimesheetApprovedTxn WITH (NOLOCK) WHERE QBTimesheetID = @TimesheetID)
			,PendingDate = (SELECT TOP 1 CONVERT(VARCHAR, CreatedDate, 100) FROM QBTimesheetPendingTxn WHERE QBTimesheetID = @TimesheetID ORDER BY CreatedDate DESC)
			,PendingTimesheetDate = (SELECT TOP 1 CONVERT(VARCHAR, CreatedDate, 101) FROM QBTimesheetPendingTxn WHERE QBTimesheetID = @TimesheetID ORDER BY CreatedDate DESC)
			,DateRange=CONVERT(VARCHAR(12), (Select Min(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = @TimesheetID AND IsDeleted = 0), 101) + SPACE(1) + '-' + SPACE(1) + 					
				CONVERT(VARCHAR(12), (Select Max(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = @TimesheetID AND IsDeleted = 0), 101) 
			,CategoryName
			,JobTitleText
			,DepartmentName  
			,BillingLocation
			,ClientJobCode
			,HiringManager
			,ApprovedName = (SELECT UM.DisplayUserName FROM QBTimesheetApprovedTxn QBTA WITH (NOLOCK)
					INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = QBTA.ApprovedBy WHERE QBTimesheetID = @TimesheetID)
  		FROM QBTimesheet TS WITH (NOLOCK)
  			INNER JOIN FinanceClientMaster CM WITH (NOLOCK) ON CM.FinanceClientID = TS.ClientID
  			INNER JOIN EmploymentMaster EM WITH (NOLOCK) ON EM.EmploymentMasterID = TS.EmploymentMasterID
			INNER JOIN CandidateMaster Cand WITH(NOLOCK) ON cand.CandidateID=EM.CandidateID
  			LEFT JOIN CandidateEffectiveBillRate CBR WITH(NOLOCK) ON CBR.EmploymentMasterID = EM.EmploymentMasterID
  			LEFT JOIN (SELECT RM.CostCenterNumber 
						,RM.RequirementID
						,S.CandidateID
						,EOTxn.EmploymentOATXNID 
						,CM.EmployeeSID								
						,CMM.CategoryName
						,RM.CostCenterNumber AS CostCenter
						,JTM.JobTitleText
						,DM.DepartmentName  
						,BillingLocation=AM.Address1
						,RM.ClientJobCode
						,HiringManager = (SELECT TOP 1 CHM.ClientHiringManagerName FROM RequirementHiringManagerTxn RHT WITH(NOLOCK)
							INNER JOIN ClientHiringManagerMaster CHM WITH(NOLOCK) ON CHM.ClientHiringManagerID = RHT.ClientHiringManagerID
							WHERE RHT.RequirementID = RM.RequirementID)
  					   FROM Selection S WITH (NOLOCK)
  					   	  INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
  					   	  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID								  
						  INNER JOIN DepartmentMaster DM  WITH (NOLOCK) ON DM.DepartmentID = RM.DepartmentID
						  LEFT JOIN CategoryMaster CMM WITH(NOLOCK) ON CMM.CategoryID = RM.CategoryID		
						  LEFT JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
						  LEFT JOIN vw_RequirementLocation RL WITH(NOLOCK) ON RL.RequirementID=RM.RequirementID
						  LEFT JOIN AddressMaster AM WITH(NOLOCK) ON AM.AddressID = RL.AddressID
  					   	  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
  					   	  INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
  					   	  INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
  					   	  LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH (NOLOCK) ON EOTxn.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
  					   	  LEFT JOIN EmploymentMaster EM WITH (NOLOCK) ON EOTxn.EmploymentMasterID = EM.EmploymentMasterID
  					   	  LEFT JOIN Employment E  WITH (NOLOCK) ON E.EmploymentOATXNID = EOTxn.EmploymentOATXNID
  					   	  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = EM.CandidateID								  
  					   ) AS CCN ON CCN.CandidateID = Cand.CandidateID	
  		               WHERE QBTimesheetID = @TimesheetID;
  
  
  		DECLARE @QBTDated AS VARCHAR(MAX);
  		SELECT 
  			@QBTDated = COALESCE(@QBTDated+', ', '')+QUOTENAME(CAST(DateNM AS VARCHAR(20)))
  		FROM
  			(
  			    SELECT DISTINCT
  			           QBTDated,
  			           CONVERT( VARCHAR(3), DATENAME(dw, CAST(QBTDated AS DATE)))+'Hours' DateNM,
  			           TS.QBTimesheetID
  			    FROM QBTimesheetWorkedHours TSWH WITH (NOLOCK)
  			         INNER JOIN QBTimesheet TS ON TS.QBTimesheetID = TSWH.QBTimesheetID
  			    WHERE TS.QBTimesheetID = @TimesheetID
  			) QBTimesheetWorkedHours
  		ORDER BY QBTimesheetID, CAST(QBTDated AS DATE);
  		     
  	   	 
  		DECLARE @DynamicPIVOT AS VARCHAR(MAX)= '';             
  			SELECT @DynamicPIVOT = 'SELECT 
  										TimesheetID = QBTimesheetID,
  										ClientID, 
  										PayRollTypeID = QBTPayRollTypeID, 
 										
 										PayRollType = (SELECT TOP 1 QBTPayRollTypeText FROM QBTPayRollTypeMaster WITH(NOLOCK) WHERE QBTPayRollTypeID =Result.QBTPayRollTypeID),
  										Notes = QBTNotes, 										
  										IsBillable = QBTIsBillable,'+@QBTDated+', (TotalHrs) TotalHrs FROM (
  											SELECT TOP 1000000  TS.QBTimesheetID,EmploymentMasterID,QBTPayRollTypeID, TSWH.QBTNotes, TSWH.QBTIsBillable,TSWH.IsDeleted,TS.ClientID, Convert(Varchar(3), Datename(dw,CAST(QBTDated as DAte))) + ''Hours'' QBTDated, TSWH.QBTHoursWorked, TS.QBTWeekNo,
  											 TotalHrs =   (Select sum((TSWH1.QBTHoursWorked))
  														 FROM QBTimesheetWorkedHours  TSWH1 WITH(NOLOCK) 
  														 Where TSWH1.QBTimesheetID = TSWH.QBTimesheetID and TSWH1.QBTPayRollTypeID = TSWH.QBTPayRollTypeID
  														 AND TS.QBTimesheetID =  '+RTRIM(LTRIM(STR(@TimesheetID)))+' and IsDeleted = '+'0'+'
  														 Group by TSWH1.QBTimesheetID,TSWH1.QBTPayRollTypeID) , 
  										QBTimesheetWorkedHoursID = (Select Max(TSWH1.QBTimesheetWorkedHoursID)
  													 FROM QBTimesheetWorkedHours  TSWH1 WITH(NOLOCK) 
  													 Where TSWH1.QBTimesheetID = TSWH.QBTimesheetID and TSWH1.QBTPayRollTypeID = TSWH.QBTPayRollTypeID
  													 Group by TSWH1.QBTimesheetID,TSWH1.QBTPayRollTypeID)  
  											FROM QBTimesheetWorkedHours  TSWH WITH(NOLOCK)
  											INNER JOIN QBTimesheet TS  ON  TS.QBTimesheetID  = TSWH.QBTimesheetID 											
  											where TS.QBTimesheetID =  '+RTRIM(LTRIM(STR(@TimesheetID)))+'and IsDeleted = '+'0'+'
  											ORDER BY  QBTimesheetID, QBTPayRollTypeID, CAST(QBTDated as DATE)
  										) Books
  									PIVOT (
  										MAX(QBTHoursWorked) FOR QBTDated IN ('+@QBTDated+')
  									) Result  ORDER BY QBTimesheetWorkedHoursID;';
  		             
  		
  		EXEC (@DynamicPIVOT);
  		EXEC Usp_SC_GetAll_TimesheetComment @TimesheetID;
  
  	END TRY
  	BEGIN CATCH 
  	    EXEC uspErrorHandling;
  	END CATCH;
  SET NOCOUNT OFF;
  END

GO

