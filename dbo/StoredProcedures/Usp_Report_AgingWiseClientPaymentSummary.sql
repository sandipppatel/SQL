

CREATE PROCEDURE [Usp_Report_AgingWiseClientPaymentSummary]
	-- =============================================
	-- Author		: Sandip Patel
	-- Create date	: 27-01-2017
	-- Description	: get specified Aging Wise client total payment summary.....
	-- Parameters	: Exec [Usp_Report_AgingWiseClientPaymentSummary]   1,20,Null
	-- Updated By   : Shailesh for Chenge the Aging formula and add Days Overdue column on 09-07-2017 
	-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 0
	,@StartDate Datetime = null
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

			IF OBJECT_ID('tempdb..#TInvoiceSummary') IS NOT NULL
			BEGIN
				DROP TABLE #TInvoiceSummary
			END

			IF @StartDate IS NULL OR @StartDate = ''
				BEGIN
				
					SELECT DATEDIFF(DAY,InvoiceDate,GETDATE()) AS Aging
					--SELECT CASE 
					--		WHEN (DATEDIFF(DAY, DATEADD(dd, ISNULL(Terms, 0), InvoiceDate), GETDATE())) > 0
					--			THEN (DATEDIFF(DAY, DATEADD(dd, ISNULL(Terms, 0), InvoiceDate), GETDATE()))
					--		ELSE 0
					--		END AS Aging
						,OpenBalance = ISNULL(Amount - (
								SELECT TOP 1 ISNULL(PaymetApplied,0) + ISNULL(DiscountAmt,0)
								FROM InvoiceMaster WITH (NOLOCK) 
								WHERE InvoiceMasterID = CID.InvoiceMasterID
								), 0)
						,FCM.ClientName
						,ISNULL(CID.InvoiceMasterID,0) as InvoiceMasterID
						,FCM.FinanceClientID AS ClientID
					INTO #TInvoiceSummary
					FROM FinanceClientMaster FCM WITH(NOLOCK)
					--INNER JOIN FinanceSourceProsClientMapping FSCM WITH(NOLOCK) ON FSCM.FinanceClientID = FCM.FinanceClientID
					--ClientMaster CM WITH (NOLOCK)
					LEFT JOIN vw_ClientAllInvoiceDetail CID WITH (NOLOCK)
						ON CID.CLIENTID = FCM.FinanceClientID
					WHERE FCM.IsActive = 1
					--AND FCM.ClientAccountTypeID = 1
					--AND FCM.ClientID <> 110
					AND FCM.ShortName IS NOT NULL
					--or CONVERT(DATE,InvoiceDate) <= CONVERT(DATE,@StartDate)

					--Select * FROM #TInvoiceSummary
					SELECT 
						ClientName
						,ISNULL([Current], 0) AS [Current]
						,ISNULL([7Days], 0) + ISNULL([Current], 0) AS [Aging7Days]
						,ISNULL([15Days], 0) + ISNULL([7Days], 0) + ISNULL([Current], 0) AS [Aging15Days]
						,ISNULL([30Days], 0) + ISNULL([15Days], 0) + ISNULL([7Days], 0) + ISNULL([Current], 0) AS [Aging30Days]
						,ISNULL([45Days], 0) + ISNULL([30Days], 0) + ISNULL([15Days], 0) + ISNULL([7Days], 0) + ISNULL([Current], 0) AS [Aging45Days]
						,ISNULL([60Days], 0) + ISNULL([45Days], 0) + ISNULL([30Days], 0) + ISNULL([15Days], 0) + ISNULL([7Days], 0) + ISNULL([Current], 0) AS [Aging60Days]
						,ISNULL([75Days], 0) + ISNULL([60Days], 0) + ISNULL([45Days], 0) + ISNULL([30Days], 0) + ISNULL([15Days], 0) + ISNULL([7Days], 0) + ISNULL([Current], 0) AS [Aging75Days]
						,ISNULL([90Days], 0) + ISNULL([75Days], 0) + ISNULL([60Days], 0) + ISNULL([45Days], 0) + ISNULL([30Days], 0) + ISNULL([15Days], 0) + ISNULL([7Days], 0) + ISNULL([Current], 0) AS [Aging90Days]
						,ISNULL([120Days], 0) + ISNULL([90Days], 0) + ISNULL([75Days], 0) + ISNULL([60Days], 0) + ISNULL([45Days], 0) + ISNULL([30Days], 0) + ISNULL([15Days], 0) + ISNULL([7Days], 0) + ISNULL([Current], 0) AS [Aging120Days]
						,ISNULL([120+Days], 0) + ISNULL([120Days], 0) + ISNULL([90Days], 0) + ISNULL([75Days], 0) + ISNULL([60Days], 0) + ISNULL([45Days], 0) + ISNULL([30Days], 0) + ISNULL([15Days], 0) + ISNULL([7Days], 0) + ISNULL([Current], 0) AS [Aging120OverDays]
						,(ISNULL([Current], 0) + ISNULL([7Days], 0) + ISNULL([15Days], 0) + ISNULL([30Days], 0) + ISNULL([45Days], 0) + ISNULL([60Days], 0) + ISNULL([75Days], 0) + ISNULL([90Days], 0) + ISNULL([120Days], 0) + ISNULL([120+Days], 0)) Total
						,ClientID--,InvoiceMasterID
						,Count(1)Over() as TotalCount
						
					FROM (
						SELECT  
							ClientName
							,OpenBalance
							,CASE 
								WHEN Aging = 0
									THEN 'Current'
								WHEN Aging BETWEEN 1
										AND 7
									THEN '7Days'
								WHEN Aging BETWEEN 8
										AND 15
									THEN '15Days'
								WHEN Aging BETWEEN 16
										AND 30
									THEN '30Days'
								WHEN Aging BETWEEN 31
										AND 45
									THEN '45Days'
								WHEN Aging BETWEEN 46
										AND 60
									THEN '60Days'
								WHEN Aging BETWEEN 61
										AND 75
									THEN '75Days'
								WHEN Aging BETWEEN 76
										AND 90
									THEN '90Days'
								WHEN Aging BETWEEN 91
										AND 120
									THEN '120Days'
								WHEN Aging > 120
									THEN '120+Days'
								END Duration
								,ClientID--,InvoiceMasterID
						FROM #TInvoiceSummary
						) src1
					PIVOT(SUM(OpenBalance) FOR Duration IN (
								[Current]
								,[7Days]
								,[15Days]
								,[30Days]
								,[45Days]
								,[60Days]
								,[75Days]
								,[90Days]
								,[120Days]
								,[120+Days]
								)) AS xx

					--UNION ALL

					SELECT 'TOTAL' AS ClientName
						,SUM(ISNULL([Current], 0)) AS [Current]
						,SUM(ISNULL([7Days], 0)) AS [Aging7Days]
						,SUM(ISNULL([15Days], 0)) AS [Aging15Days]
						,SUM(ISNULL([30Days], 0)) AS [Aging30Days]
						,SUM(ISNULL([45Days], 0)) AS [Aging45Days]
						,SUM(ISNULL([60Days], 0)) AS [Aging60Days]
						,SUM(ISNULL([75Days], 0)) AS [Aging75Days]
						,SUM(ISNULL([90Days], 0)) AS [Aging90Days]
						,SUM(ISNULL([120Days], 0)) AS [Aging120Days]
						,SUM(ISNULL([120+Days], 0)) AS [Aging120OverDays]
						,SUM((ISNULL([Current], 0) + ISNULL([7Days], 0) + ISNULL([15Days], 0) + ISNULL([30Days], 0) + ISNULL([45Days], 0) + ISNULL([60Days], 0) + ISNULL([75Days], 0) + ISNULL([90Days], 0) + ISNULL([120Days], 0) + ISNULL([120+Days], 0))) Total
						,Count(1)Over() as TotalCount
					FROM (
						SELECT ClientName
							,OpenBalance
							,CASE 
								WHEN Aging = 0
									THEN 'Current'
								WHEN Aging BETWEEN 1
										AND 7
									THEN '7Days'
								WHEN Aging BETWEEN 8
										AND 15
									THEN '15Days'
								WHEN Aging BETWEEN 16
										AND 30
									THEN '30Days'
								WHEN Aging BETWEEN 31
										AND 45
									THEN '45Days'
								WHEN Aging BETWEEN 46
										AND 60
									THEN '60Days'
								WHEN Aging BETWEEN 61
										AND 75
									THEN '75Days'
								WHEN Aging BETWEEN 76
										AND 90
									THEN '90Days'
								WHEN Aging BETWEEN 91
										AND 120
									THEN '120Days'
								WHEN Aging > 120
									THEN '120+Days'
								END Duration
						FROM #TInvoiceSummary
						) src1
					PIVOT(SUM(OpenBalance) FOR Duration IN (
								[Current]
								,[7Days]
								,[15Days]
								,[30Days]
								,[45Days]
								,[60Days]
								,[75Days]
								,[90Days]
								,[120Days]
								,[120+Days]
								)) AS xx;

								DROP TABLE #TInvoiceSummary
	
				END

				ELSE
					BEGIN
						SELECT DATEDIFF(DAY,InvoiceDate,GETDATE()) AS Aging
						--SELECT CASE 
						--	WHEN (DATEDIFF(DAY, DATEADD(dd, ISNULL(Terms, 0), InvoiceDate), @StartDate)) > 0
						--		THEN (DATEDIFF(DAY, DATEADD(dd, ISNULL(Terms, 0), InvoiceDate), @StartDate))
						--	ELSE 0
						--	END AS Aging
						,OpenBalance = ISNULL(OpenBalance - (
								SELECT TOP 1 ISNULL(PaymetApplied,0) + ISNULL(DiscountAmt,0)
								FROM InvoiceMaster WITH (NOLOCK)
								WHERE InvoiceMasterID = CID.InvoiceMasterID
								), 0)
						,FCM.ClientName
						,CID.InvoiceMasterID
						,FCM.FinanceClientID AS ClientID
					INTO #TInvoiceSummaryy
					FROM FinanceClientMaster FCM WITH(NOLOCK)
					--ClientMaster CM WITH (NOLOCK)
					LEFT JOIN vw_ClientAllInvoiceDetail CID WITH (NOLOCK)
						ON CID.CLIENTID = FCM.FinanceClientID
					WHERE FCM.IsActive = 1
					AND CONVERT(DATE,InvoiceDate) <= CONVERT(DATE,@StartDate)
					--AND FCM.ClientAccountTypeID = 1
					--AND FCM.ClientID <> 110
					AND FCM.ShortName IS NOT NULL

					--Select * FROM vw_ClientAllInvoiceDetail
					SELECT 
						ClientName
						,ISNULL([Current], 0) AS [Current]
						,ISNULL([7Days], 0) + ISNULL([Current], 0) AS [Aging7Days]
						,ISNULL([15Days], 0) + ISNULL([7Days], 0) + ISNULL([Current], 0) AS [Aging15Days]
						,ISNULL([30Days], 0) + ISNULL([15Days], 0) + ISNULL([7Days], 0) + ISNULL([Current], 0) AS [Aging30Days]
						,ISNULL([45Days], 0) + ISNULL([30Days], 0) + ISNULL([15Days], 0) + ISNULL([7Days], 0) + ISNULL([Current], 0) AS [Aging45Days]
						,ISNULL([60Days], 0) + ISNULL([45Days], 0) + ISNULL([30Days], 0) + ISNULL([15Days], 0) + ISNULL([7Days], 0) + ISNULL([Current], 0) AS [Aging60Days]
						,ISNULL([75Days], 0) + ISNULL([60Days], 0) + ISNULL([45Days], 0) + ISNULL([30Days], 0) + ISNULL([15Days], 0) + ISNULL([7Days], 0) + ISNULL([Current], 0) AS [Aging75Days]
						,ISNULL([90Days], 0) + ISNULL([75Days], 0) + ISNULL([60Days], 0) + ISNULL([45Days], 0) + ISNULL([30Days], 0) + ISNULL([15Days], 0) + ISNULL([7Days], 0) + ISNULL([Current], 0) AS [Aging90Days]
						,ISNULL([120Days], 0) + ISNULL([90Days], 0) + ISNULL([75Days], 0) + ISNULL([60Days], 0) + ISNULL([45Days], 0) + ISNULL([30Days], 0) + ISNULL([15Days], 0) + ISNULL([7Days], 0) + ISNULL([Current], 0) AS [Aging120Days]
						,ISNULL([120+Days], 0) + ISNULL([120Days], 0) + ISNULL([90Days], 0) + ISNULL([75Days], 0) + ISNULL([60Days], 0) + ISNULL([45Days], 0) + ISNULL([30Days], 0) + ISNULL([15Days], 0) + ISNULL([7Days], 0) + ISNULL([Current], 0) AS [Aging120OverDays]
						,(ISNULL([Current], 0) + ISNULL([7Days], 0) + ISNULL([15Days], 0) + ISNULL([30Days], 0) + ISNULL([45Days], 0) + ISNULL([60Days], 0) + ISNULL([75Days], 0) + ISNULL([90Days], 0) + ISNULL([120Days], 0) + ISNULL([120+Days], 0)) Total
						,ClientID--,InvoiceMasterID
						,Count(1)Over() as TotalCount
						
					FROM (
						SELECT  
							ClientName
							,OpenBalance
							,CASE 
								WHEN Aging = 0
									THEN 'Current'
								WHEN Aging BETWEEN 1
										AND 7
									THEN '7Days'
								WHEN Aging BETWEEN 8
										AND 15
									THEN '15Days'
								WHEN Aging BETWEEN 16
										AND 30
									THEN '30Days'
								WHEN Aging BETWEEN 31
										AND 45
									THEN '45Days'
								WHEN Aging BETWEEN 46
										AND 60
									THEN '60Days'
								WHEN Aging BETWEEN 61
										AND 75
									THEN '75Days'
								WHEN Aging BETWEEN 76
										AND 90
									THEN '90Days'
								WHEN Aging BETWEEN 91
										AND 120
									THEN '120Days'
								WHEN Aging > 120
									THEN '120+Days'
								END Duration
								,ClientID--,InvoiceMasterID
						FROM #TInvoiceSummaryy
						) src1
					PIVOT(SUM(OpenBalance) FOR Duration IN (
								[Current]
								,[7Days]
								,[15Days]
								,[30Days]
								,[45Days]
								,[60Days]
								,[75Days]
								,[90Days]
								,[120Days]
								,[120+Days]
								)) AS xx

					--UNION ALL

					SELECT 'TOTAL' AS ClientName
						,SUM(ISNULL([Current], 0)) AS [Current]
						,SUM(ISNULL([7Days], 0)) AS [Aging7Days]
						,SUM(ISNULL([15Days], 0)) AS [Aging15Days]
						,SUM(ISNULL([30Days], 0)) AS [Aging30Days]
						,SUM(ISNULL([45Days], 0)) AS [Aging45Days]
						,SUM(ISNULL([60Days], 0)) AS [Aging60Days]
						,SUM(ISNULL([75Days], 0)) AS [Aging75Days]
						,SUM(ISNULL([90Days], 0)) AS [Aging90Days]
						,SUM(ISNULL([120Days], 0)) AS [Aging120Days]
						,SUM(ISNULL([120+Days], 0)) AS [Aging120OverDays]
						,SUM((ISNULL([Current], 0) + ISNULL([7Days], 0) + ISNULL([15Days], 0) + ISNULL([30Days], 0) + ISNULL([45Days], 0) + ISNULL([60Days], 0) + ISNULL([75Days], 0) + ISNULL([90Days], 0) + ISNULL([120Days], 0) + ISNULL([120+Days], 0))) Total
						,Count(1)Over() as TotalCount
					FROM (
						SELECT ClientName
							,OpenBalance
							,CASE 
								WHEN Aging = 0
									THEN 'Current'
								WHEN Aging BETWEEN 1
										AND 7
									THEN '7Days'
								WHEN Aging BETWEEN 8
										AND 15
									THEN '15Days'
								WHEN Aging BETWEEN 16
										AND 30
									THEN '30Days'
								WHEN Aging BETWEEN 31
										AND 45
									THEN '45Days'
								WHEN Aging BETWEEN 46
										AND 60
									THEN '60Days'
								WHEN Aging BETWEEN 61
										AND 75
									THEN '75Days'
								WHEN Aging BETWEEN 76
										AND 90
									THEN '90Days'
								WHEN Aging BETWEEN 91
										AND 120
									THEN '120Days'
								WHEN Aging > 120
									THEN '120+Days'
								END Duration
						FROM #TInvoiceSummaryy
						) src1
					PIVOT(SUM(OpenBalance) FOR Duration IN (
								[Current]
								,[7Days]
								,[15Days]
								,[30Days]
								,[45Days]
								,[60Days]
								,[75Days]
								,[90Days]
								,[120Days]
								,[120+Days]
								)) AS xx;

								DROP TABLE	#TInvoiceSummaryy
					END

		

		SET NOCOUNT OFF;

	END TRY
	BEGIN CATCH 
		IF @@ERROR <> 0
		EXEC dbo.Usperrorhandling
	END CATCH
END

GO

