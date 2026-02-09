



CREATE PROCEDURE [Usp_QBTEmployeeData_ClientwiseTimeSheetSearch]
/*
	Author		:	Shailesh Desai
	Created date:	16-12-2016
	Description :	Get QBTEmployeeData_ClientwiseTimeSheet.......
 	Parameters	:	Exec [Usp_QBTEmployeeData_ClientwiseTimeSheetSearch] 1 , 20, 20				
*/
	@PageNo INT=1,
	@PageSize INT=0,
	@StartDate DATETIME = NULL,
	@EndDate DATETIME = NULL,
	@ClientID int =0
AS       
BEGIN          
	BEGIN TRY
	SET NOCOUNT ON; 
		--declare  @firstRecord int	
	--SET @firstRecord = (@pageNo - 1) * @pageSize  
	
	IF @StartDate IS NULL
		BEGIN
			SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))
		END

		IF @EndDate IS NULL
		BEGIN
			SET @EndDate = GETDATE()
		END;


		Create Table #QBTimesheetIDs (QBTimesheetID int, QBTimesheetWorkedHoursIDa INT )

		Insert into #QBTimesheetIDs(QBTimesheetID,QBTimesheetWorkedHoursIDa )
		SELECT DISTINCT
				   A.QBTimesheetID , A.QBTimesheetWorkedHoursID
			 FROM
			 (
				SELECT DISTINCT
					  QBTW.QBTimesheetWorkedHoursID,
					  QB.QBTimesheetID
				FROM QBTimesheet QB WITH (NOLOCK)
					INNER JOIN QBTimesheetWorkedHours QBTW WITH (NOLOCK) ON QBTW.QBTimesheetID = QB.QBTimesheetID
				WHERE QB.ClientID = @ClientID
					 AND QBTHoursWorked > 0
				    AND IsDeleted = 0
			 ) A
			 LEFT JOIN
			 (
				SELECT QBTimesheetWorkedHoursID,
					  x.Data
				FROM InvoiceDetail WITH (NOLOCK)
					CROSS APPLY dbo.Split(InvoiceDetail.QBTimesheetWorkedHoursID, ',') x
				WHERE InvoiceMasterID IN
				(
				    SELECT InvoiceMasterID
				    FROM InvoiceMaster WITH (NOLOCK)
				    WHERE ClientID = @ClientID
				)
			 ) B ON A.QBTimesheetWorkedHoursID = B.Data
			 WHERE B.Data IS NULL;

		-----Select * from #QBTimesheetIDs
		--Select @ClientID,@StartDate,@EndDate 
		DECLARE @WeekDay VARCHAR(50)
		SET @WeekDay = (Select Weekend from FinanceClientMaster WHere FinanceClientID = @ClientID)

		   SELECT	DISTINCT QB.QBTimesheetID,
			QBTimesheetWorkedHoursID,
			REPLACE(IsNULL(CMM.FirstName,''),' ','') +' '+ rtrim(isnull(CMM.LastName,'')) as EmployeeName,	
			QBTDated,
			QBTHoursWorked,
			FCM.ClientName,
			QBTNotes,
			--ISNULL(CEBR.EffectiveBillRate,0) As PayRate,
			ISNULL((SELECT TOP 1 ISNULL(CE.EffectiveBillRate, CB.EffectiveBillRate) EffectiveBillRate
				FROM CandidateEffectiveBillRate CB WITH (NOLOCK)
					LEFT JOIN CandidateEffectiveBillRateCommentTxn CE WITH (NOLOCK) ON CB.CandidateEffectiveBillRateID = CE.CandidateEffectiveBillRateID
				WHERE cb.EmploymentMasterID = QB.EmploymentMasterID
					 --AND CB.QBTPayRollTypeID = QBTW.QBTPayRollTypeID
					 AND (((QBTW.QBTPayRollTypeID in (14,15,16,18,20,21,22))
								AND CB.QBTPayRollTypeID  = 9)
								OR 
								((QBTW.QBTPayRollTypeID in (17,19))
								AND CB.QBTPayRollTypeID  = 10)
								OR
								((QBTW.QBTPayRollTypeID not in (14, 15,16,18,20,21,22)) and 
								CB.QBTPayRollTypeID = QBTW.QBTPayRollTypeID))
				ORDER BY CASE
						   WHEN CAST(CE.EffectiveDate AS DATE) > CAST(QBTW.QBTDated AS DATE)
						   THEN CE.EffectiveDate
					    END ASC,
					    CASE
						   WHEN CAST(CE.EffectiveDate AS DATE) <= CAST(QBTW.QBTDated AS DATE)
						   THEN CE.EffectiveDate
					    END DESC , CE.CreatedDate DESC
			 ),(
			 SELECT TOP 1 ISNULL(CE.EffectiveBillRate, CB.EffectiveBillRate) EffectiveBillRate
				FROM CandidateEffectiveBillRate CB WITH (NOLOCK)
					LEFT JOIN CandidateEffectiveBillRateCommentTxn CE WITH (NOLOCK) ON CB.CandidateEffectiveBillRateID = CE.CandidateEffectiveBillRateID
				WHERE cb.EmploymentMasterID = QB.EmploymentMasterID
					 --AND CB.QBTPayRollTypeID = QBTW.QBTPayRollTypeID
					 AND (((QBTW.QBTPayRollTypeID in (10))
								AND CB.QBTPayRollTypeID  = 9))
				ORDER BY CASE
						   WHEN CAST(CE.EffectiveDate AS DATE) > CAST(QBTW.QBTDated AS DATE)
						   THEN CE.EffectiveDate
					    END ASC,
					    CASE
						   WHEN CAST(CE.EffectiveDate AS DATE) <= CAST(QBTW.QBTDated AS DATE)
						   THEN CE.EffectiveDate
					    END DESC , CE.CreatedDate DESC)) As PayRate,
			QB.ClientID,			
			CAST(QBTHoursWorked * ISNULL((SELECT TOP 1 ISNULL(CE.EffectiveBillRate, CB.EffectiveBillRate) EffectiveBillRate
				FROM CandidateEffectiveBillRate CB WITH (NOLOCK)
					LEFT JOIN CandidateEffectiveBillRateCommentTxn CE WITH (NOLOCK) ON CB.CandidateEffectiveBillRateID = CE.CandidateEffectiveBillRateID
				WHERE cb.EmploymentMasterID = QB.EmploymentMasterID
					 --AND CB.QBTPayRollTypeID = QBTW.QBTPayRollTypeID
					 AND (((QBTW.QBTPayRollTypeID in (14,15,16,18,20,21,22))
								AND CB.QBTPayRollTypeID  = 9)
								OR 
								((QBTW.QBTPayRollTypeID in (17,19))
								AND CB.QBTPayRollTypeID  = 10)
								OR
								((QBTW.QBTPayRollTypeID not in (14, 15,16,18,20,21,22)) and 
								CB.QBTPayRollTypeID = QBTW.QBTPayRollTypeID))
				ORDER BY CASE
						   WHEN CAST(CE.EffectiveDate AS DATE) > CAST(QBTW.QBTDated AS DATE)
						   THEN CE.EffectiveDate
					    END ASC,
					    CASE
						   WHEN CAST(CE.EffectiveDate AS DATE) <= CAST(QBTW.QBTDated AS DATE)
						   THEN CE.EffectiveDate
					    END DESC , CE.CreatedDate DESC
			 ),(SELECT TOP 1 ISNULL(CE.EffectiveBillRate, CB.EffectiveBillRate) EffectiveBillRate
				FROM CandidateEffectiveBillRate CB WITH (NOLOCK)
					LEFT JOIN CandidateEffectiveBillRateCommentTxn CE WITH (NOLOCK) ON CB.CandidateEffectiveBillRateID = CE.CandidateEffectiveBillRateID
				WHERE cb.EmploymentMasterID = QB.EmploymentMasterID
					 --AND CB.QBTPayRollTypeID = QBTW.QBTPayRollTypeID
					 AND (((QBTW.QBTPayRollTypeID in (10))
								AND CB.QBTPayRollTypeID  = 9))
				ORDER BY CASE
						   WHEN CAST(CE.EffectiveDate AS DATE) > CAST(QBTW.QBTDated AS DATE)
						   THEN CE.EffectiveDate
					    END ASC,
					    CASE
						   WHEN CAST(CE.EffectiveDate AS DATE) <= CAST(QBTW.QBTDated AS DATE)
						   THEN CE.EffectiveDate
					    END DESC , CE.CreatedDate DESC)) as decimal(8,2)) As Amount,
			QPTM.QBTPayRollTypeText,
			--CONVERT(VARCHAR(6), DATEADD(WEEK, DATEDIFF(WEEK, 1, DATEADD(WK, 
			--(QB.QBTWeekNo-1), + STR(QB.QBTYear) + '-01-01')), 0), 107) + SPACE(1) + '-' + SPACE(1) + CONVERT(VARCHAR(6), DATEADD(WEEK, DATEDIFF(WEEK, 1, DATEADD(WK, 
			--(QB.QBTWeekNo-1), STR(QB.QBTYear) + '-01-01')), 6), 107) AS WeekDates,

			--Comment By Shailesh Desai ON 05 - DEC - 2018
			--CONVERT(VARCHAR(6), (Select Min(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) + SPACE(1) + '-' + SPACE(1) + 
			--CONVERT(VARCHAR(6), (Select Max(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) AS WeekDates,
			--END Comment By Shailesh Desai ON 05 - DEC - 2018

			--Case WHEN @WeekDay = 'Saturday'
			--		THEN 
			--			CONVERT(VARCHAR(6),DATEADD(wk,QB.QBTWeekNo - 1,DATEADD(yy,QB.QBTYear-1900,0)-1), 107) + SPACE(1) + '-' + SPACE(1) + 
			--			CONVERT(VARCHAR(6),DATEADD(wk,QB.QBTWeekNo,DATEADD(yy,QB.QBTYear-1900,0)-1)-1, 107)
			--		WHEN @WeekDay = 'Friday'
			--		THEN 
			--			CONVERT(VARCHAR(6),DATEADD(wk,QB.QBTWeekNo - 1,DATEADD(yy,QB.QBTYear-1900,0)-2), 107) + SPACE(1) + '-' + SPACE(1) + 
			--			CONVERT(VARCHAR(6),DATEADD(wk,QB.QBTWeekNo,DATEADD(yy,QB.QBTYear-1900,0)-2)-1, 107)
			--		ELSE 
			--			CONVERT(VARCHAR(6),DATEADD(wk,QB.QBTWeekNo - 1,DATEADD(yy,QB.QBTYear-1900,0)), 107) + SPACE(1) + '-' + SPACE(1) + 
			--			CONVERT(VARCHAR(6),DATEADD(wk,QB.QBTWeekNo,DATEADD(yy,QB.QBTYear-1900,0))-1, 107)
			--		END  WeekDates,

			WeekDates = (Select WeekDates from [dbo].Udf_GetWeeklyDatesByClient(QB.QBTYear , @ClientID, QB.QBTWeekNo)),
			QB.QBTWeekNo,
			COUNT(0) over() as TotalCount 
			FROM QBTimesheet QB WITH(NOLOCK)
				 INNER JOIN QBTimesheetWorkedHours QBTW WITH(NOLOCK) ON QBTW.QBTimesheetID = QB.QBTimesheetID
				 INNER JOIN EmploymentMaster EMM WITH(NOLOCK) ON EMM.EmploymentMasterID = QB.EmploymentMasterID
				 INNER join CandidateMaster CMM WITH(NOLOCK) ON CMM.CandidateID=EMM.CandidateID
				 INNER Join FinanceClientMaster FCM ON FCM.FinanceClientID = QB.ClientID
				 --INNER Join ClientMaster CM ON CM.ClientID = QB.ClientID
				 Left Join QBTPayRollTypeMaster QPTM ON QPTM.QBTPayRollTypeID = QBTW.QBTPayRollTypeID
				 --LEFT OUTER JOIN dbo.Split(  STUFF( 
					--(Select ','+ CAST(QBTimesheetWorkedHoursID as varchar(MAX)) from InvoiceDetail WITH (NOLOCK) Where InvoiceMasterID in 
					--(Select InvoiceMasterID from InvoiceMaster With(NOLOCK) Where ClientID = @ClientID ) for xml path('') 
					--),1,1,''),',') X ON  X.Data = QBTW.QBTimesheetWorkedHoursID


				--LEFT JOIN QBTimesheetApprovedTxn QBTA WITH(NOLOCK) ON QBTA.QBTimesheetID = QB.QBTimesheetID
				 WHERE  QB.ClientId=@ClientID
					AND QBTW.QBTIsBillable = 1 
					AND QBTW.IsDeleted = 0
					--AND X.Data is null
					AND EXists(Select 1 from #QBTimesheetIDs Where QBTimesheetID = QB.QBTimesheetID and QBTimesheetWorkedHoursIDa = QBTW.QBTimesheetWorkedHoursID )
					--AND (QB.IsInvoice IS NULL OR QB.IsInvoice = 0)
					AND  QBTHoursWorked > 0 
					--AND QBTA.IsApproved = 1
					AND CAST( QBTW.QBTDated AS DATE) 
								BETWEEN  CAST(@StartDate AS DATE)
									AND CAST(@EndDate AS DATE)
					AND EXISTS (Select 1 from CandidateEffectiveBillRate CBR WITH(NOLOCK)
						  INNER JOIN CandidateEffectiveBillRateCommentTxn CBRT WITH(NOLOCK) ON CBR.CandidateEffectiveBillRateID = CBRT.CandidateEffectiveBillRateID
						  Where EmploymentMasterID = QB.EmploymentMasterID and CBRT.IsStatus = 1)

			Order by QBTW.QBTimesheetWorkedHoursID
			OPTION( MAXRECURSION 10000)

			--OFFSET @firstRecord rows
			--FETCH NEXT @pageSize rows only Option (recompile);
			 
			DROP TABLE #QBTimesheetIDs
	
	 SET NOCOUNT OFF
	END TRY       
	BEGIN CATCH
			EXEC uspErrorHandling 
	END CATCH;
END

GO

