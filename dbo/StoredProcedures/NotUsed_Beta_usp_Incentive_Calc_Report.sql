CREATE PROCEDURE [NotUsed_Beta_usp_Incentive_Calc_Report]
	--Author		:	Haresh Kyada
	--Update date	:	12-09-2019
	--Description	:	Get Incentive Calc Report details...................
	--Parameters	:	Exec [NotUsed_Beta_usp_Incentive_Calc_Report]  1,2,2017,2017,0, 1081,1
	--DECLARE	
 @Quarter INT= NULL 
,@QuarterEnd INT= NULL 
,@Year INT= NULL 
,@YearEnd INT=NULL
,@UserID INT = 0
,@LoggedInUserID INT= 0 ----347
,@CompanyID TINYINT = 1
AS
BEGIN
	BEGIN TRY
		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON;			

		DECLARE @Today DATE,
			@MonthsBack INT;
		SET @Today = GETDATE();
		SET @MonthsBack = 3;


		DECLARE @LoggedInRole int =0
		--if start date or end date is not given get current quarter data 
		IF @Quarter IS NULL 
			BEGIN
				SET @Quarter = DATEPART(QUARTER,GETDATE())
			END
		IF(@QuarterEnd IS NULL)
			BEGIN
				SET @QuarterEnd=NULL
			END
		IF @Year IS NULL
			BEGIN
				SET @Year = DATEPART(YEAR,GETDATE())
			END
		IF @YearEnd IS NULL
			BEGIN
				SET @YearEnd = DATEPART(YEAR,GETDATE())
			END
		
		
		IF OBJECT_ID('tempdb..#tblUserID')IS NOT NULL
			BEGIN
				 DROP TABLE #tblUserID
			END
		IF OBJECT_ID('tempdb..#Rehires')IS NOT NULL
			BEGIN
				 DROP TABLE #Rehires
			END
	---DROP TABLE #Rehires 	
		SELECT ROW_NUMBER() OVER (
				  PARTITION BY s.CandidateID
				  ORDER BY OATXN.OfferAcceptedID DESC) RowNum,
				OATXN.OfferAcceptedID,epsd.EmploymentProjectStatusMasterID,s.CandidateID, ISNULL(enddate.EEDate,OAM.OfferAcceptedEndDate)as Enddate
				into #Rehires 
				FROM SingleSelection SS WITH (NOLOCK)
					INNER JOIN Selection S WITH (NOLOCK) 
						ON S.SelectionID = SS.SelectionID
					INNER JOIN MultipleSelection MS WITH (NOLOCK) 
						ON MS.SelectionID = SS.SelectionID
							AND Ms.ActionTaken=7	
					INNER JOIN OfferAcceptedTXN OATXN WITH (NOLOCK) 
						ON OATXN.MultipleSelectionID = MS.MultipleSelectionID
					INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) 
						ON OAM.OfferAcceptedID = OATXN.OfferAcceptedID
					INNER JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) 
						ON EOAT.OfferAcceptedTXNID = OATXN.OfferAcceptedTXNID
					INNER JOIN EmploymentOfferAcceptedTXN eOtxn WITH(NOLOCK)
						ON eOtxn.OfferAcceptedTXNID=EOAT.OfferAcceptedTXNID
					LEFT JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)
						ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID	
			
					LEFT OUTER JOIN (
						SELECT EmploymentOATXNID , MAX(EmploymentExpectedEndDate)  AS EEDate
						FROM EmploymentEnd ED WITH(NOLOCK) 
							WHERE ModifiedDate = (SELECT MAX(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)
								WHERE ED.EmploymentOATXNID = ED1.EmploymentOATXNID GROUP BY ED1.EmploymentOATXNID)
								GROUP BY ED.EmploymentOATXNID 
							) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID
						WHERE EPSD.EmploymentProjectStatusMasterID IN (2,3,4,5,6,7,8,9) 




		CREATE TABLE #tblUserID(UserID INT,RoleID INT)
		SELECT TOP 1 @LoggedInRole=RoleID FROM UserRoles WITH(NOLOCK) WHERE RoleID in(1,5,6,17)
			AND UserID=@LoggedInUserID			
			
		IF(@UserID=0 OR @UserID IS NULL)
				BEGIN
					WITH UserReporting AS (
						SELECT ReportAuthorityID, UserID, ParentUserID
						FROM UserReportAuthority WITH (NOLOCK) 
							WHERE ParentUserID = @LoggedInUserID -- this condition defines the ultimate ancestors in your chain, change it as appropriate
						UNION ALL
							SELECT m.ReportAuthorityID, m.UserID, m.ParentUserID
							FROM UserReportAuthority m WITH (NOLOCK) 
							JOIN UserReporting ON m.ParentUserID = UserReporting.UserID
						)
						INSERT INTO #tblUserID
						Select UserID,RoleID FROM
						(SELECT UR.UserID,um.RoleID
							FROM UserReporting UR WITH (NOLOCK) 
							inner join UserMaster UM ON um.UserID=UR.UserID
						UNION 
							select @LoggedInUserID,@LoggedInRole)m
				END
			ELSE IF @LoggedInRole NOT IN(1,5,6,17)
				BEGIN
					INSERT INTO #tblUserID
					SELECT um.UserID,um.RoleID
						FROM UserMaster UM WITH (NOLOCK) WHERE um.UserID=@UserID
				END
			
			;WITH OfferData as (SELECT SS.SelectionID
				,UMTR.RoleID as TRRoleID
				,susr.UserId  as TRUserID
				,UMSA.RoleID AS SARoleID
				,SAUser.UserID as SAUserID
				,Ms.CreationDate
				--,DATEDIFF(DD, newoffer.OfferAcceptedStartDate, newoffer.OfferAcceptedEndDate) as WorkingDays
				,DATEDIFF(DD, newoffer.OfferAcceptedStartDate, CASE WHEN newoffer.OfferAcceptedEndDate < GETDATE() THEN newoffer.OfferAcceptedEndDate ELSE  GETDATE() END) as WorkingDays
				,newoffer.OfferAcceptedStartDate
				,newoffer.OfferAcceptedEndDate

				,ActualBillRate=CONVERT(DECIMAL(10,2),(EMP.BillRate - (EMP.BillRate * (
				Select  CASE WHEN ISNULL((Select DiscountPercentage from ClientDiscount WITH(NOLOCK) WHERE DiscountTypeID =4 and ClientID = rm.ClientID),0) = 0.000 
					THEN 0.0239
					ELSE
					(Select DiscountPercentage from ClientDiscount WITH(NOLOCK) WHERE DiscountTypeID =4 and ClientID = rm.ClientID)
					 END
				)))  )
				,ActualPayRate=CONVERT(DECIMAL(10,2),(EMP.PayRate * 1.17) )

				,Margins=((EMP.BillRate - (EMP.BillRate * (
					Select  CASE WHEN ISNULL((Select DiscountPercentage from ClientDiscount WITH(NOLOCK) WHERE DiscountTypeID =4 and ClientID = rm.ClientID),0) = 0.000 
						THEN 0.0239
						ELSE
						(Select DiscountPercentage from ClientDiscount WITH(NOLOCK) WHERE DiscountTypeID =4 and ClientID = rm.ClientID)
						 END
					))) - (EMP.PayRate * 1.17)) 
				,BillRateFromClient=EMP.BillRate
				,PayRateToCandidate=EMP.PayRate
				,GPM=Convert(decimal(8,2),(((EMP.BillRate- (EMP.BillRate * (
				Select  CASE WHEN ISNULL((Select DiscountPercentage from ClientDiscount WITH(NOLOCK) WHERE DiscountTypeID =4 and ClientID = rm.ClientID),0) = 0.000 
					THEN 0.0239
					ELSE
					(Select DiscountPercentage from ClientDiscount WITH(NOLOCK) WHERE DiscountTypeID =4 and ClientID = rm.ClientID)
					 END
				))) - (EMP.PayRate * 1.17)) / CASE WHEN Convert(decimal(8,2),EMP.BillRate) = 0 THEN 1 ELSE  Convert(decimal(8,2),EMP.BillRate) END) * 100) 
			
				,CurrentWorking=CASE WHEN newoffer.OfferAcceptedStartDate <= GETDATE() 
							AND ((EPSM.EmploymentProjectStatusMasterID IN (6,8) AND datediff(DD, newoffer.OfferAcceptedStartDate, newoffer.OfferAcceptedEndDate) >= 30) --For Terminate/resignation should complete 30 days 
							OR ((EPSM.EmploymentProjectStatusMasterID NOT IN (6,8) OR EPSM.EmploymentProjectStatusMasterID IS NULL) AND  datediff(DD, newoffer.OfferAcceptedStartDate, newoffer.OfferAcceptedEndDate) >= 30 )
						) THEN 
							1
						ELSE 0
						END				
				,S.CandidateID
				,CandidateName=Concat(CM.FirstName,' ' ,CM.LastName)
				,CLM.ClientName
				,RM.RequirementID
				,RM.RequirementCode
				,JTM.JobTitleText												
				,CASE WHEN Rehires.enddate > DATEADD(MONTH, -@MonthsBack,newoffer.OfferAcceptedStartDate) THEN 1 ELSE 0 END as Rehired
			FROM SingleSelection SS WITH (NOLOCK)
			INNER JOIN Selection S WITH (NOLOCK) 
				ON S.SelectionID = SS.SelectionID
			INNER JOIN MultipleSelection MS WITH (NOLOCK) 
				ON MS.SelectionID = SS.SelectionID
					AND Ms.ActionTaken=7	
			LEFT JOIN MultipleSelection subUser WITH(NOLOCK)
				ON subUser.SelectionID=S.SelectionID AND subUser.ActionTaken=3--recruiter
			LEFT JOIN SubmissionTXN sTxn WITH(NOLOCK)
				ON sTxn.MultipleSelectionID=subUser.MultipleSelectionID
			LEFT JOIN SubmissionByUser susr WITH(NOLOCK)
				ON susr.SubmissionID=sTxn.SubmissionID
			LEFT JOIN UserMaster UMTR WITH(NOLOCK)
				ON UMTR.UserID=susr.UserID AND UMTR.IsActive=1	
			LEFT JOIN MultipleSelection SAUser WITH(NOLOCK)
				ON SAUser.SelectionID=S.SelectionID AND SAUser.ActionTaken=1 --Search Associates	
			LEFT JOIN UserMaster UMSA WITH(NOLOCK) 
				ON UMSA.UserID=SAUser.UserID	AND UMSA.IsActive=1		
			--FOR OFFER ACCEPTED
			INNER JOIN OfferAcceptedTXN OATXN WITH (NOLOCK) 
				ON OATXN.MultipleSelectionID = MS.MultipleSelectionID
			INNER JOIN OfferAcceptedMaster newoffer WITH (NOLOCK) 
				ON newoffer.OfferAcceptedID = OATXN.OfferAcceptedID

			INNER JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) 
				ON EOAT.OfferAcceptedTXNID = OATXN.OfferAcceptedTXNID
			
			LEFT  JOIN Employment EMP WITH (NOLOCK)  ON EMP.EmploymentOATXNID=EOAT.EmploymentOATXNID
			INNER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) 
				ON EPSD.EmploymentOATXNID = EOAT.EmploymentOATXNID
			INNER JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) 
				ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID
			INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) 
				ON HSM.HiringStatusID = newoffer.HiringStatusID
			LEFT JOIN Employment ED WITH(NOLOCK)
				ON ED.EmploymentOATXNID = EOAT.EmploymentOATXNID						
			--RELATIVE DATA
			LEFT JOIN ActionMaster AM WITH (NOLOCK) 
				ON AM.ActionID = MS.ActionTaken
			LEFT JOIN CandidateMaster CM WITH (NOLOCK) 
				ON CM.CandidateID = S.CandidateID
			LEFT JOIN RequirementMaster RM WITH (NOLOCK) 
				ON RM.RequirementID = S.RequirementID
			LEFT JOIN ClientMaster CLM WITH (NOLOCK) 
				ON CLM.ClientID = RM.ClientID
			LEFT JOIN JobTitleMaster JTM WITH (NOLOCK) 
				ON JTM.JobTitleID = RM.JobTitleID
			LEFT JOIN #Rehires Rehires on Rehires.CandidateID=s.CandidateID and Rehires.RowNum=2
				  AND Rehires.Enddate BETWEEN  DATEADD(MONTH,-3,ED.EmploymentStartDate) and ED.EmploymentStartDate
			WHERE
				DATEPART(QUARTER,newoffer.OfferAcceptedStartDate) between  @Quarter and @QuarterEnd
				AND DATEPART(YEAR,newoffer.OfferAcceptedStartDate) between  @Year AND @YearEnd
				AND ss.ActionID in(7)
				AND newoffer.HiringStatusID=2
				AND Ms.CompanyID=@CompanyID
			)
		,finalData AS (
			SELECT SelectionID
				,SARoleID AS RoleID
				,SAUserID AS UserID
				,CreationDate
				,CurrentWorking
				,ActualBillRate
				,ActualPayRate
				,Margins
				,GPM
				,WorkingDays
				,OfferAcceptedStartDate
				,OfferAcceptedEndDate
				,BillRateFromClient
				,PayRateToCandidate
				,CandidateID
				,CandidateName
				,ClientName
				,RequirementID
				,RequirementCode
				,JobTitleText
				,Rehired
			FROM OfferData aa WHERE SARoleID in(10,30,31,36)
			UNION ALL
			SELECT SelectionID
				,TRRoleID AS RoleID
				,TRUserID AS UserID
				,CreationDate
				,CurrentWorking
				,ActualBillRate
				,ActualPayRate
				,Margins
				,GPM
				,WorkingDays
				,OfferAcceptedStartDate
				,OfferAcceptedEndDate
				,BillRateFromClient
				,PayRateToCandidate
				,CandidateID
				,CandidateName
				,ClientName
				,RequirementID
				,RequirementCode
				,JobTitleText	
				,Rehired
			 FROM OfferData aa where TRRoleID in(8,13,34,35,14)				
			)
		
		select 
			um.UserID
			,um.DisplayUserName AS  UserName
			,um.UserID
			,UM.RoleID
			,aa.SelectionID
			,CurrentWorking
			,ActualBillRate
			,ActualPayRate
			,Margins=CONVERT(DECIMAL(10,2),Margins)
			,GPM
			,WorkingDays
			,OfferAcceptedStartDate
			,OfferAcceptedEndDate
			,BillRateFromClient
			,PayRateToCandidate
			,aa.CreationDate
			--,PropAmount =(SELECT top 1 ProposedAmount
			--			  FROM IncentiveConfigMaster IC WITH(NOLOCK)
			--			  WHERE Quarters = DATEPART(QUARTER, ActionTakenDate)
			--				   AND Years = DATEPART(YEAR, ActionTakenDate)
			--				   AND RoleID = AA.RoleID
			--				   AND ((  IC.ConditionID = 1 AND AA.Margins>0 AND AA.Margins < IC.MarginMin)
			--					    OR (IC.ConditionID = 2 AND (AA.Margins >= IC.MarginMin and AA.Margins <= IC.MarginMax))
			--					    OR (IC.ConditionID = 3 AND AA.Margins >= IC.MarginMin))
			
			
			--)
			,IsPaid=ISNULL(icTxn.IsPaid,0)
			,icTxn.IsApproved
			,ProposedAmount=CASE WHEN CurrentWorking=1 THEN  ISNULL(IC.ProposedAmount,0) ELSE 0 END
			,IC.IncentiveConfigID
			,UnpaidIncentive=CASE WHEN (DATEADD(MONTH,8, TUAF.UserActiveFromDate)>GETDATE()
					AND DATEADD(MONTH, 6, TUAF.UserActiveFromDate)<=GETDATE())
					THEN 1 
				ELSE 0 END
			,aa.CandidateID
			,aa.CandidateName
			,aa.ClientName
			,aa.RequirementID
			,aa.RequirementCode
			,aa.JobTitleText
			,Count(1)Over() TotalCount
			,Rehired
			FROM UserMaster UM WITH(NOLOCK)
			left JOIN finalData aa WITH(NOLOCK)
				ON aa.UserID=UM.UserID
			LEFT JOIN IncentiveConfigMaster IC WITH(NOLOCK)
				ON Quarters = DATEPART(QUARTER, CreationDate)
					AND Years = DATEPART(YEAR, CreationDate)
				AND IC.RoleID = aa.RoleID
				AND ((IC.ConditionID = 1 AND IC.IncentiveTypeID=CASE WHEN Rehired=1 THEN 4 ELSE  2 END AND AA.Margins>0 AND AA.Margins < IC.MarginMin)
				OR (IC.ConditionID = 2 AND IC.IncentiveTypeID=CASE WHEN Rehired=1 THEN 4 ELSE  2 END AND (AA.Margins >= IC.MarginMin and AA.Margins <= IC.MarginMax))
				OR (IC.ConditionID = 3 AND IC.IncentiveTypeID=CASE WHEN Rehired=1 THEN 4 ELSE  2 END AND AA.Margins >= IC.MarginMin))
			LEFT JOIN IncentiveConfirmationTxn icTxn WITH(NOLOCK)
				ON aa.SelectionID=icTxn.SelectionID
			LEFT JOIN (SELECT UserID,MAX(UserActiveFromDate) AS UserActiveFromDate 
				FROM UserActiveFrom WITH (NOLOCK) GROUP BY UserID
				)AS TUAF ON TUAF.UserID=aa.UserID 	
			
			WHERE ((@LoggedInRole NOT IN(1,5,6,17) AND um.UserID IN( SELECT UserID FROM #tblUserID))
					  or(@LoggedInRole  IN(1,5,6,17) AND 1=1))
			AND UM.UserID = CASE 
					WHEN @UserID > 0
						THEN @UserID
					ELSE UM.UserID
					END 
			AND UM.RoleID IN(10,30,31,36,8,13,34,35,14)
			AND UM.IsActive=1
			AND um.CompanyID=@CompanyID
			ORDER BY UM.RoleID 


			--hardship bonus

			
		IF OBJECT_ID('tempdb..#Hardship')IS NOT NULL
			BEGIN
				 DROP TABLE #Hardship
			END

		CREATE TABLE #Hardship
		(
			UserID INT, 
			SelectionID INT,
			PriorityID INT, 
			CallStatus INT, 
			SubmissionStatus INT, 
			InterviewID int,
			GPM DECIMAL(8,2),
			ShortlistedStatus INT,
			ShortlistCount INT,  
			Months INT, 
			Quarters INT,
			Years INT
		) 
		INSERT INTO #Hardship(UserID, SelectionID,PriorityID,CallStatus,SubmissionStatus,InterviewID,GPM,ShortlistCount,ShortlistedStatus,Months,Quarters,Years)
		SELECT MS.UserID
			,ss.SelectionID
			,CASE WHEN ss.PriorityID<>4 THEN 1 ELSE NULL END PriorityID
			,CASE WHEN  CallConfirm.CallCount > 0 THEN 1 ELSE null END AS CallStatus
			,sm.SubmissionStatus
			,im.InterviewID
			,GPM=CASE WHEN OAM.HiringStatusID=2 THEN  ((e.BillRate - (e.BillRate * (
					Select  CASE WHEN ISNULL((Select DiscountPercentage from ClientDiscount WITH(NOLOCK) WHERE DiscountTypeID =4 and ClientID = rm.ClientID),0) = 0.000 
						THEN 0.0239
						ELSE
						(Select DiscountPercentage from ClientDiscount WITH(NOLOCK) WHERE DiscountTypeID =4 and ClientID = rm.ClientID)
						 END
					))) - (e.PayRate * 1.17)) ELSE 0 END	
			--,GPM=Oam.BillRateFromClient- CASE WHEN OAM.PayRateTypeID=2 THEN  oam.PayRateToCandidate /40 
			--						WHEN oam.PayRateTypeID=3 THEN oam.PayRateToCandidate/80 
			--						WHEN oam.PayRateTypeID=4 THEN oam.PayRateToCandidate/200
			--						WHEN oam.PayRateTypeID=5 THEN oam.PayRateToCandidate/2080
			--						ELSE 
			--							oam.PayRateToCandidate
			--						END 
			,ShortM.ShortlistedStatus
			,CASE WHEN ShortM.ShortlistedStatus=2 THEN 1 ELSE 0 END
			,Months=DATEPART(MONTH,ISNULL(OAM.OfferAcceptedStartDate,ms.ActionTakenDate))  
			,Quarters=DATEPART(QUARTER,ISNULL(OAM.OfferAcceptedStartDate,ms.ActionTakenDate))  
			,Years=DATEPART(YEAR,ISNULL(OAM.OfferAcceptedStartDate,ms.ActionTakenDate)) 
		FROM MultipleSelection MS WITh(NOLOCK)
		inner join Selection SS WITh(NOLOCK) 
			ON SS.SelectionID=Ms.SelectionID
		Inner join RequirementMaster RM WITH(NOLOCK) 
			ON RM.RequirementID=SS.RequirementID
		inner join UserMaster UM WITh(NOLOCK) 
			on um.UserID=ms.UserID
		LEFT JOIN MultipleSelection MSSub WITh(NOLOCK) 
			ON MSSub.SelectionID=ss.SelectionID AND MSSub.ActionTaken=3
		left join SubmissionTXN ST WITh(NOLOCK) 
			on st.MultipleSelectionID=MSSub.MultipleSelectionID
		left join SubmissionMaster SM WITh(NOLOCK) 
			on sm.SubmissionID=st.SubmissionID and sm.SubmissionStatus=2
		LEFT JOIN MultipleSelection MSInt WITh(NOLOCK) 
			ON MSInt.SelectionID=ss.SelectionID AND MSInt.ActionTaken=5
		
		LEFT JOIN MultipleSelection MSShort WITH(NOLOCK) 
			ON MSShort.SelectionID=ss.SelectionID AND MSShort.ActionTaken=4
		LEFT JOIN ShortlistedMaster ShortM WITH(NOLOCK) 
			ON ShortM.MultipleSelectionID=MSShort.MultipleSelectionID --AND ShortM.ShortlistedStatus=2

		left join InterviewTXN IT WITh(NOLOCK) 
			on IT.MultipleSelectionID=MSInt.MultipleSelectionID
		left join InterviewMaster IM WITh(NOLOCK) 
			on IM.InterviewID=IT.InterviewID AND IM.InterviewAppeal=2 AND im.InterviewResultID in(3,4)
		LEFT JOIN MultipleSelection MSOffer WITh(NOLOCK) 
			ON MSOffer.SelectionID=ss.SelectionID AND MSOffer.ActionTaken=7
		left join OfferAcceptedTXN oTax WITh(NOLOCK) 
			on oTax.MultipleSelectionID=MSOffer.MultipleSelectionID
		left join OfferAcceptedMaster OAM WITh(NOLOCK) 
			on OAM.OfferAcceptedID=oTax.OfferAcceptedID AND OAM.HiringStatusID=2 
			LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON EOAT.OfferAcceptedTXNID = oTax.OfferAcceptedTXNID
		LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOAT.EmploymentOATXNID
		LEFT JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID			
		LEFT JOIN Employment E WITH(NOLOCK) ON E.EmploymentOATXNID = EOAT.EmploymentOATXNID
		left join (
			SELECT CandidateID,RequirementID,COUNT(0) AS CallCount FROM CandidateCallConversationTxn
			WHERE DATEPART(QUARTER,CandidateCallConversationDate) BETWEEN @Quarter AND @QuarterEnd
				AND DATEPART(YEAR,CandidateCallConversationDate) BETWEEN @Year AND @YearEnd
			GROUP BY CandidateID,RequirementID
		) AS CallConfirm on CallConfirm.CandidateID=ss.CandidateID and CallConfirm.RequirementID=ss.RequirementID
		WHERE Ms.ActionTaken=1
		AND DATEPART(QUARTER,ISNULL(OAM.OfferAcceptedStartDate,ms.ActionTakenDate)) between @Quarter AND @QuarterEnd
		AND DATEPART(YEAR,ISNULL(OAM.OfferAcceptedStartDate,ms.ActionTakenDate)) between @Year AND @YearEnd
		AND UM.RoleID IN(10,30,31,36)
	
		INSERT INTO #Hardship(UserID, SelectionID,PriorityID,CallStatus,SubmissionStatus,InterviewID,GPM,ShortlistCount,ShortlistedStatus,Months,Quarters,Years)
		SELECT UM.UserID
			,ss.SelectionID
			,CASE WHEN ss.PriorityID<>4 THEN 1 ELSE NULL END PriorityID
			--,CASE WHEN  CallConfirm.CallCount > 0 THEN 1 ELSE null END AS CallStatus
			,CallConfirm.CallCount AS CallStatus
			,sm.SubmissionStatus
			,im.InterviewID
			,GPM=CASE WHEN OAM.HiringStatusID=2 THEN  ((e.BillRate - (e.BillRate * (
					Select  CASE WHEN ISNULL((Select DiscountPercentage from ClientDiscount WITH(NOLOCK) WHERE DiscountTypeID =4 and ClientID = rm.ClientID),0) = 0.000 
						THEN 0.0239
						ELSE
						(Select DiscountPercentage from ClientDiscount WITH(NOLOCK) WHERE DiscountTypeID =4 and ClientID = rm.ClientID)
						 END
					))) - (e.PayRate * 1.17)) ELSE 0 END
			--,GPM=((e.BillRate - (e.BillRate* (
			--		Select  CASE WHEN ISNULL((Select DiscountPercentage from ClientDiscount WITH(NOLOCK) WHERE DiscountTypeID =4 and ClientID = rm.ClientID),0) = 0.000 
			--			THEN 0.0239
			--			ELSE
			--			(Select DiscountPercentage from ClientDiscount WITH(NOLOCK) WHERE DiscountTypeID =4 and ClientID = rm.ClientID)
			--			 END
			--		))) - (CASE WHEN e.PayRateTypeID=2 THEN  e.PayRate /40 
			--						WHEN e.PayRateTypeID=3 THEN e.PayRate/80 
			--						WHEN e.PayRateTypeID=4 THEN e.PayRate/200
			--						WHEN e.PayRateTypeID=5 THEN e.PayRate/2080
			--						ELSE 
			--							e.PayRate
			--						END  * 1.17)) 

			--,GPM=                                         Oam.BillRateFromClient- CASE WHEN OAM.PayRateTypeID=2 THEN  oam.PayRateToCandidate /40 
			--						WHEN oam.PayRateTypeID=3 THEN oam.PayRateToCandidate/80 
			--						WHEN oam.PayRateTypeID=4 THEN oam.PayRateToCandidate/200
			--						WHEN oam.PayRateTypeID=5 THEN oam.PayRateToCandidate/2080
			--						ELSE 
			--							oam.PayRateToCandidate
			--						END 
							
			,ShortM.ShortlistedStatus
			,CASE WHEN ShortM.ShortlistedStatus=2 THEN 1 ELSE 0 END
			,Months=DATEPART(MONTH,ISNULL(OAM.OfferAcceptedStartDate,ms.ActionTakenDate))  
			,Quarters=DATEPART(QUARTER,ISNULL(OAM.OfferAcceptedStartDate,ms.ActionTakenDate))  
			,Years=DATEPART(YEAR,ISNULL(OAM.OfferAcceptedStartDate,ms.ActionTakenDate)) 
		FROM MultipleSelection MS WITH(NOLOCK)
		inner join Selection SS WITH(NOLOCK) 
			ON SS.SelectionID=Ms.SelectionID
		Inner join RequirementMaster RM WITH(NOLOCK) 
			ON RM.RequirementID=SS.RequirementID
		left join SubmissionTXN ST WITH(NOLOCK) 
			on st.MultipleSelectionID=MS.MultipleSelectionID
		left join SubmissionMaster SM WITH(NOLOCK) 
			on sm.SubmissionID=st.SubmissionID and sm.SubmissionStatus=2
		LEFT JOIN SubmissionByUser susr WITH(NOLOCK)
				ON susr.SubmissionID=ST.SubmissionID
		LEFT JOIN UserMaster UM WITH(NOLOCK)
				ON UM.UserID=susr.UserID AND UM.IsActive=1	

		LEFT JOIN MultipleSelection MSShort WITH(NOLOCK) 
			ON MSShort.SelectionID=ss.SelectionID AND MSShort.ActionTaken=4
		LEFT JOIN ShortlistedMaster ShortM WITH(NOLOCK) 
			ON ShortM.MultipleSelectionID=MSShort.MultipleSelectionID --AND ShortM.ShortlistedStatus=2
		LEFT JOIN MultipleSelection MSInt WITH(NOLOCK) 
			ON MSInt.SelectionID=ss.SelectionID AND MSInt.ActionTaken=5
		left join InterviewTXN IT WITH(NOLOCK) 
			on IT.MultipleSelectionID=MSInt.MultipleSelectionID
		left join InterviewMaster IM WITH(NOLOCK) 
			on IM.InterviewID=IT.InterviewID AND IM.InterviewAppeal=2 AND im.InterviewResultID in(3,4)
		LEFT JOIN MultipleSelection MSOffer WITH(NOLOCK) 
			ON MSOffer.SelectionID=ss.SelectionID AND MSOffer.ActionTaken=7
		left join OfferAcceptedTXN oTax WITH(NOLOCK) 
			on oTax.MultipleSelectionID=MSOffer.MultipleSelectionID
		left join OfferAcceptedMaster OAM WITH(NOLOCK) 
			on OAM.OfferAcceptedID=oTax.OfferAcceptedID AND OAM.HiringStatusID=2 
		LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON EOAT.OfferAcceptedTXNID = oTax.OfferAcceptedTXNID
		LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOAT.EmploymentOATXNID
		LEFT JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID			
		LEFT JOIN Employment E WITH(NOLOCK) ON E.EmploymentOATXNID = EOAT.EmploymentOATXNID
		left join (
			SELECT CandidateID,RequirementID,COUNT(0) AS CallCount FROM CandidateCallConversationTxn
			WHERE DATEPART(QUARTER,CandidateCallConversationDate) BETWEEN @Quarter AND @QuarterEnd
				AND DATEPART(YEAR,CandidateCallConversationDate) BETWEEN @Year AND @YearEnd
			GROUP BY CandidateID,RequirementID
		) AS CallConfirm on CallConfirm.CandidateID=ss.CandidateID and CallConfirm.RequirementID=ss.RequirementID
		WHERE Ms.ActionTaken=3
		AND DATEPART(QUARTER,ISNULL(OAM.OfferAcceptedStartDate,ms.ActionTakenDate)) between @Quarter AND @QuarterEnd
		AND DATEPART(YEAR,ISNULL(OAM.OfferAcceptedStartDate,ms.ActionTakenDate)) between @Year AND @YearEnd
		AND UM.RoleID IN(8,13,34,35,14)

		SELECT um.RoleID, um.UserID
				,um.DisplayUserName as UserName
				,u.Months
				,DateName( month , DateAdd( month , u.Months , -1 )) as MonthNames
				,u.Quarters
				,u.Years
				,COUNT(u.InterviewID) InterviewCount
				,ISNULL(SUM(u.GPM),0) Margins
				,COUNT(SubmissionStatus) as SubmissionCount 
				,COUNT(ShortlistCount) as ShortlistedCount
				,SUM(CallStatus) as CallStatus 
				,ISNULL(SUM(PriorityID),1) as PriorityID
				--,CASE 
				--	WHEN UM.RoleID IN(10,30,31,36) AND SUM(u.GPM)>=5 THEN 
				--		CASE WHEN COUNT(u.InterviewID) >= 5 THEN
				--			CASE WHEN COUNT(SubmissionStatus) < 40 THEN  
				--				CASE WHEN ISNULL(SUM(CallStatus),1) > ISNULL(COUNT(PriorityID),1) * 0.50  THEN
				--					2500
				--				ELSE 
				--					0					
				--				END	 
				--			ELSE	
				--				2500								
				--			END
				--		ELSE 
				--			0
				--		END
				--	WHEN UM.RoleID IN(8,34,35) AND SUM(u.GPM)>=5 THEN  
				--		CASE WHEN COUNT(u.InterviewID) >= 5 THEN
				--			CASE WHEN COUNT(SubmissionStatus) < 40 THEN 
				--				CASE WHEN COUNT(SubmissionStatus) >= 20 AND COUNT(ShortlistedStatus)>=(COUNT(SubmissionStatus)*0.75)  THEN 
				--					5000
				--				ELSE 
				--					0
				--				END
				--			ELSE 
				--				5000
				--			END 
				--		ELSE 
				--			0
				--		END
				--END ProposedAmount
				,CASE 
					WHEN UM.RoleID IN(10,30,31,36) AND SUM(u.GPM)>=ICM.MarginMin THEN 
						CASE WHEN COUNT(u.InterviewID) >= 5 THEN
							CASE WHEN COUNT(SubmissionStatus) < 40 THEN  
								CASE WHEN ISNULL(SUM(CallStatus),1) > ISNULL(COUNT(PriorityID),1) * 0.50  THEN
									ICM.ProposedAmount
								ELSE 
									0					
								END	 
							ELSE	
								ICM.ProposedAmount							
							END
						ELSE 
							0
						END
					WHEN UM.RoleID IN(8,13,34,35,14) AND SUM(u.GPM)>=ICM.MarginMin THEN  
						CASE WHEN COUNT(u.InterviewID) >= 5 THEN
							CASE WHEN COUNT(SubmissionStatus) < 40 THEN 
								CASE WHEN COUNT(SubmissionStatus) >= 20 AND COUNT(ShortlistCount)>=(COUNT(SubmissionStatus)*0.75)  THEN 
									ICM.ProposedAmount 
								ELSE 
									0
								END
							ELSE 
								ICM.ProposedAmount
							END 
						ELSE 
							0
						END
				END ProposedAmount
			from UserMaster UM WITH (NOLOCK) 
			INNER JOIN #Hardship u 
				ON u.UserID=um.UserID
				--remove this if not work
			LEFT JOIN IncentiveConfigMaster ICM WITH(NOLOCK) ON ICM.RoleID=um.RoleID
				AND icm.Years=u.Years AND icm.Quarters=u.Quarters AND IncentiveTypeID=3
				--end of comment
			WHERE ((@LoggedInRole NOT IN(1,5,6,17) AND um.UserID IN( SELECT UserID FROM #tblUserID))
					  or(@LoggedInRole  IN(1,5,6,17) AND 1=1))
			AND UM.UserID = CASE 
					WHEN @UserID > 0
						THEN @UserID
					ELSE UM.UserID
					END 
			AND UM.RoleID IN(10,30,31,36,8,13,34,35,14)
			AND UM.IsActive=1
			AND um.CompanyID=@CompanyID
			--GROUP BY um.UserID,um.DisplayUserName,u.Months,u.Quarters,u.Years,um.RoleID
			GROUP BY um.UserID,um.DisplayUserName,u.Months,u.Quarters,u.Years,um.RoleID,MarginMin,ProposedAmount
			ORDER BY Um.UserID,u.Years,u.Months
			drop table #Hardship			 
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

