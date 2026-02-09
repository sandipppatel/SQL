
CREATE PROCEDURE [Usp_ConsultantWorkBetweenDates]
	/*-- =============================================
	--		Author: Nehal Thakkar
	-- Create date: 4th April 2016
	-- Description: Consultant work between dates
	--	Parameters: Exec [Usp_ConsultantWorkBetweenDates] 
	   DECLARE	
	-- =============================================*/

@ClientID int = 0,
	@AccountMgrID int = 0,
	@StartDate datetime = NULL, --'2019-01-01',  -- '11/01/2011 12:00:00 AM'
	@EndDate datetime = NULL --'2019-03-31'
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF(@ClientID = 0)
               BEGIN 
                    SET @ClientID = null
               END

          IF(@AccountMgrID = 0)
               BEGIN
                    SET @AccountMgrID = null
               END

          ;WITH ConsWork as (
          SELECT 
				   -- CM.CandidateID, 		 
					CLM.ClientName,
					RM.RequirementCode,
                    JTM.JobTitleText,
                    CM.FirstName + ' ' + CM.LastName As CandidateName,
                    TRName = (SELECT TOP 1 um.DisplayUserName
                                   FROM MultipleSelection     ms
                                        INNER JOIN UserMaster UM ON um.RoleID = 8 AND ms.UserID = um.UserID
                                   WHERE SelectionID = s.SelectionID
                                   ORDER BY ActionTaken ASC),                    
                    RC.DisplayUserName as 'RCName', 
					AMName = (SELECT UMA.DisplayUserName FROM UserMaster UMA 								
										WHERE UMA.UserID = CASE WHEN @AccountMgrID is not null THEN
																RUT.AccountManager
															ELSE
																CLH.AccountManagerID
															END),																                          
                    CONVERT(VARCHAR,OAM.OfferAcceptedStartDate,101)  as StartDate,                    
					CONVERT(VARCHAR,isnull(EE.EmploymentExpectedEndDate,oam.OfferAcceptedEndDate),101) As EndDate,					
					E.BillRate As BillRate,
					--RR.BillRateFromClient AS BillRate,
					
					isnull(CDStandard.CDPS*100,0) AS StandardDiscount,							
                    isnull(CDVolume.CDPV*100,0) AS VolumeDiscount,
                    isnull(CDPrompt.CDPP*100,0) AS PromptDiscount,
                    isnull(CDVMSTool.CDPVMS*100,0) AS VMSToolDiscount,
					--VMSToolDiscount = CASE 
					--					WHEN DATEDIFF(day, E.EmploymentStartDate, GETDATE()) >= 180 AND @ClientID = 23
					--						THEN E.BillRate * 0.05
					--					END,
					TotalDiscount=isnull(CDStandard.CDPS*100,0)+
                    isnull(CDVolume.CDPV*100,0) +
                    isnull(CDPrompt.CDPP*100,0) +
                    isnull(CDVMSTool.CDPVMS*100,0),
					ActualBillRate = CASE 
										WHEN DATEDIFF(day, E.EmploymentStartDate, GETDATE()) >= 180 AND CLM.ClientID = 23
											THEN E.BillRate - ((E.BillRate * isnull(CDStandard.CDPS,0))+(E.BillRate * 0.05)+(E.BillRate * isnull(CDVolume.CDPV,0))+(E.BillRate * isnull(CDPrompt.CDPP,0))) 
										ELSE
											E.BillRate - ((E.BillRate * isnull(CDStandard.CDPS,0))+(E.BillRate * isnull(CDVMSTool.CDPVMS,0))+(E.BillRate * isnull(CDVolume.CDPV,0))+(E.BillRate * isnull(CDPrompt.CDPP,0))) 
										END, 
					--E.BillRate - ((E.BillRate * isnull(CDStandard.CDPS,0))+(E.BillRate * isnull(CDVMSTool.CDPVMS,0))+(E.BillRate * isnull(CDVolume.CDPV,0))+(E.BillRate * isnull(CDPrompt.CDPP,0))) ActualBillRate,
                    E.PayRate As PayRate,                    
					GrossPayrollCost = CASE 
										WHEN OAM.ContractTypeID=1 OR OAM.ContractTypeID = 4 -- For W2 or W2-ExhibitA(An extra document added to W2 contract type)
											THEN E.PayRate*1.17
										WHEN OAM.ContractTypeID = 2 OR OAM.ContractTypeID = 3 -- For C2C or W2/C2C
											THEN E.PayRate * 1										  
										END,
					--Take below column for Markupattained = 1 - (GrosspayrollCost/ActualBillRate)
					--Take below column for GPM on Actual Bill Rate = ActualBillRate - GrosspayrollCost


					--Start Added By Shailesh Desai For Get Hours from Finance TimeCard --

					(SELECT SUM(QBTWH.QBTHoursWorked) from QBTimesheetWorkedHours QBTWH WITH(NOLOCK)
					INNER JOIN QBTimesheet QBT WITH(NOLOCK) ON QBT.QBTimesheetID = QBTWH.QBTimesheetID
					WHERE QBT.EmploymentMasterID = EM.EmploymentMasterID
					AND (Convert(DateTime,QBTWH.QBTDated,101) >= Convert(DateTime,@StartDate,101)
							AND Convert(DateTime,QBTWH.QBTDated,101) >= Convert(DateTime,OAM.OfferAcceptedStartDate,101)
							AND Convert(DateTime,QBTWH.QBTDated,101) <= Convert(DateTime,@EndDate,101)
							AND Convert(DateTime,QBTWH.QBTDated,101) <= Convert(DateTime,isnull(EE.EmploymentExpectedEndDate,oam.OfferAcceptedEndDate),101)
						)
					)AS EmpHrs,

					--END Added By Shailesh Desai For Get Hours from Finance TimeCard --


                    --(SELECT str(sum(CAST(QB_Total_Minutes AS float))/60,6,2) 
                    --FROM QuickBookTimesheetMaster 
                    --WHERE QB_Employee_Id=QBEM.QB_Employee_Id
                    --     AND (Convert(DateTime,QB_Txn_Date,101) >= Convert(DateTime,@StartDate,101) 
                    --     AND Convert(DateTime,QB_Txn_Date,101) >= Convert(DateTime,OAM.OfferAcceptedStartDate,101)
                    --     AND Convert(DateTime,QB_Txn_Date,101) <= Convert(DateTime,@EndDate,101)
                    --     AND Convert(DateTime,QB_Txn_Date,101) <= Convert(DateTime,isnull(EE.EmploymentExpectedEndDate,oam.OfferAcceptedEndDate),101)
                    --     )
                    --) AS EmpHrs
                    --,   
				
				                 
                    --Take below column for Total revenue = Actual Bill Rate * EmpHrs
					--Take below column for Total Cost = GrosspayrollCost * EmpHrs
					--Take below column for Gross Margin = Total Revenue - Total Cost									                    
					--Take below column for Min 10% Offer Exp / RCI Cost = Actual Bill Rate * 0.1
					--Take below column for Net profit = Total Revenue - (Total Cost + Min 10% Offer Exp / RCI Cost)
					--Take below column for Commission on Net Margin = Net Profit * 0.1
                    
					ContractType =	CASE WHEN OAM.ContractTypeID = 1                                                    
										THEN 'W2'
										ELSE
										CASE WHEN OAM.ContractTypeID = 2
											THEN 'C2C'
											ELSE
											CASE WHEN OAM.ContractTypeID = 3
												THEN 'W2/C2C'
												ELSE
												CASE WHEN OAM.ContractTypeID = 4
														THEN 'W2-ExhibitA'
													ELSE
														CASE WHEN OAM.ContractTypeID = 5
															THEN 'Other'
															ELSE
																CASE WHEN OAM.ContractTypeID = 3
																	THEN 'Contract-To-Hire'
																END
														END
												END
											END
										END
									END,
					CONVERT(VARCHAR,(SELECT MAX(QB_Txn_Date) 
									FROM QuickBookTimesheetMaster QBTM 
									WHERE QBEM.QB_Employee_Id=QBTM.QB_Employee_Id),101)	As cutoffdate					
          FROM Selection S WITH (NOLOCK)
               INNER JOIN MultipleSelection MS WITH (NOLOCK) 
                    ON MS.SelectionID = S.SelectionID
			   INNER JOIN SingleSelection SS WITH(NOLOCK) -------- Add Table by Sandip Patel, because of SingleSelection table containts only last selected stage.					
					ON S.SelectionID = SS.SelectionID     
               INNER JOIN CandidateMaster AS CM WITH (NOLOCK) 
                    ON CM.CandidateID = S.CandidateID
               INNER JOIN RequirementMaster RM WITH (NOLOCK) 
                    ON RM.RequirementID = S.RequirementID
			   INNER JOIN RequirementRate RR WITH(NOLOCK)
				ON RR.RequirementID = RM.RequirementID
               LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) 
                    ON RUT.RequirementID = RM.RequirementID
               LEFT JOIN UserMaster AS AccountMGR WITH (NOLOCK) 
                    ON AccountMGR.UserID=RUT.AccountManager
               LEFT JOIN UserMaster AS RC WITH (NOLOCK) 
                    ON RC.UserID= RUT.ResourceCoordinator
               INNER JOIN ClientMaster CLM WITH (NOLOCK) 
                    ON CLM.ClientID = RM.ClientID
			   INNER JOIN ClientHolding CLH WITH (NOLOCK)
					ON CLM.ClientID = CLH.ClientID
               LEFT JOIN 
               (
                    SELECT CD.ClientID, CD.DiscountPercentage as CDPS
						FROM ClientDiscount CD											
						WHERE CD.DiscountTypeID = 1							                       
               ) CDStandard on CDStandard.ClientID =  CLM.ClientID  
               LEFT JOIN 
                    (
						SELECT CD.ClientID, CD.DiscountPercentage as CDPV
							FROM ClientDiscount CD                            
							WHERE CD.DiscountTypeID = 2								                       
                    )CDVolume on CDVolume.ClientID = CLM.ClientID        
               LEFT JOIN 
                    (
						SELECT CD.ClientID, CD.DiscountPercentage as CDPP
							FROM ClientDiscount CD                            
                            WHERE CD.DiscountTypeID = 3								                       
                    )CDPrompt on CDPrompt.ClientID = CLM.ClientID
               LEFT JOIN 
                    (
						SELECT CD.ClientID, CD.DiscountPercentage as CDPVMS
							FROM ClientDiscount CD                            
                            WHERE CD.DiscountTypeID = 4								
                    )CDVMSTool on CDVMSTool .ClientID = CLM.ClientID                  
               LEFT JOIN JobTitleMaster JTM WITH (NOLOCK) 
                    ON JTM.JobTitleID = RM.JobTitleID                      
               LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) 
                    ON OAT.MultipleSelectionID = MS.MultipleSelectionID
               LEFT OUTER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) 
                    ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
               LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) 
                    ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
               LEFT OUTER JOIN EmploymentMaster EM WITH (NOLOCK) 
                    ON EM.EmploymentMasterID = EOATXN.EmploymentMasterID
               LEFT OUTER JOIN Employment AS E WITH (NOLOCK) 
                    ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
			--LEFT OUTER JOIN EmploymentEnd AS EE ON EE.EmploymentOATXNID = EOATXN.EmploymentOATXNID
               LEFT OUTER JOIN (
                    SELECT EmploymentOATXNID,EmploymentExpectedEndDate,
                    ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
                    FROM EmploymentEnd                 
                    ) EE ON EE.EmploymentOATXNID = EOATXN.EmploymentOATXNID AND destrank=1
               
               LEFT OUTER JOIN EmploymentProjectStatusDetail EPST WITH (NOLOCK) 
                    ON EPST.EmploymentOATXNID = EOATXN.EmploymentOATXNID
               LEFT OUTER JOIN QuickBookEmployeeMaster AS QBEM WITH (NOLOCK) ON (QBEM.QB_Employee_Id = EM.QB_Employee_Id)
               --LEFT OUTER JOIN QuickBookTimesheetMaster AS QBTM WITH (NOLOCK) On (QBTM.QB_Employee_Id = QBEM.QB_Employee_Id)
     WHERE MS.ActionTaken = 7 -- Offer Accepted
		  AND SS.ActionID = 7 -- Added by Sandip Patel. (Offer Accepted Action)
          AND RM.ClientID = isnull(@ClientID,RM.ClientID)
          AND OAM.HiringStatusID = 2 -- Hired		   
          AND E.EmploymentStartDate <= @EndDate
		  --AND EE.EmploymentExpectedEndDate > = @StartDate		  
		  --AND CONVERT(VARCHAR,isnull(EE.EmploymentExpectedEndDate,oam.OfferAcceptedEndDate),101) > = @StartDate
		  AND (EE.EmploymentExpectedEndDate >= @StartDate or oam.OfferAcceptedEndDate>= @StartDate)  
          AND RM.ClientID <> 110 -- Rangam Inhouse client
		  AND RUT.AccountManager = isnull(@AccountMgrID,RUT.AccountManager)
		  AND CLM.ClientAccountTypeID = 1 --Do not include Talon account 
		  --AND CLM.IsActive = 1               
          )
          Select 	
				    --wrk.CandidateID,	  
				  wrk.ClientName
				  ,wrk.RequirementCode
				  ,wrk.JobTitleText
				  ,wrk.CandidateName
				  ,isnull(wrk.TRName,'') As TRName
				  ,isnull(wrk.RCName,'') As RCName
				  ,isnull(wrk.AMName,'') As AMName
				  ,wrk.StartDate
				  ,wrk.EndDate			  
				  ,isnull(wrk.BillRate,0) As BillRate				  
				  ,isnull(wrk.StandardDiscount,0) As StandardDiscount
				  ,isnull(wrk.VolumeDiscount,0) As VolumeDiscount
				  ,isnull(wrk.PromptDiscount, 0) As PromptDiscount
				  ,isnull(wrk.VMSToolDiscount, 0) As VMSToolDiscount
				  ,ActualBillRate = cast(round(isnull(wrk.ActualBillRate, 0),2) As numeric(15,2))
				  ,isnull(wrk.PayRate, 0) As PayRate
				  ,GrossPayrollCost = cast(round(isnull(wrk.GrossPayrollCost, 0),2) As numeric(10,2))
				  ,MarkupAttained = cast(round(isnull(1 - (wrk.GrosspayrollCost/wrk.ActualBillRate),0)*100,3) as numeric(36,3)) --cast(round(2.6419804452,3) as numeric(36,3))
				  ,GPM = cast(round(isnull((wrk.ActualBillRate - wrk.GrosspayrollCost),0),2) As numeric(15,2))--GPMonActualBillRate - Nipul - 06/20/2019
				  ,HoursWorkedOrBilled = isnull(wrk.EmpHrs, 0)
				  ,EmpHrs = isnull(wrk.EmpHrs, 0)
				  ,TotalRevenue = cast(round(isnull((wrk.ActualBillRate * wrk.EmpHrs),0),2) As numeric(10,2))
				  ,Cost = cast(round(isnull((wrk.GrosspayrollCost * wrk.EmpHrs),0),2) As numeric(10,2)) -- TotalCost - Nipul - 06/20/2019
				  ,GrossMargin = cast(round(isnull(((wrk.ActualBillRate * wrk.EmpHrs) - (wrk.GrosspayrollCost * wrk.EmpHrs)),0),2) As numeric(10,2))
				  ,Min10profit = cast(round(isnull((wrk.ActualBillRate * wrk.EmpHrs * 0.1),0),2) As numeric(10,2)) --Min10OfferExpOrRCICost - Nipul - 06/20/2019
				  ,Netprofit = cast(round(isnull(((wrk.ActualBillRate * wrk.EmpHrs) - ((wrk.GrosspayrollCost * wrk.EmpHrs) + (wrk.ActualBillRate * wrk.EmpHrs * 0.1))),0),2) As numeric(10,2)) --Total Revenue - (Total Cost + Min 10% Offer Exp / RCI Cost)
				  ,CommisionOnGP = cast(round(isnull(((wrk.ActualBillRate * wrk.EmpHrs) - ((wrk.GrosspayrollCost * wrk.EmpHrs) + (wrk.ActualBillRate * wrk.EmpHrs * 0.1)))* 0.1,0),2) As numeric(10,2)) -- CommissionOnNetMargin - Nipul - 06/20/2019
				  ,wrk.ContractType
				  ,wrk.cutoffdate			
				  ,Count(1) Over() TotalCount 
		FROM ConsWork wrk
		--where wrk.RequirementCode = 'RCI-ZON-6236-1'
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

