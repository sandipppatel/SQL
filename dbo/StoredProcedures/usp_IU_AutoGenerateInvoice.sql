

CREATE PROCEDURE [usp_IU_AutoGenerateInvoice]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 04-03-2019
-- Description	: Auto Generate Invoice based on Client. 
-- Parameters	: Exec [usp_IU_AutoGenerateInvoice] 15
-- =============================================
--Declare 
@ClientID INT = 0,
@UserID	INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
              
             IF OBJECT_ID('Tempdb..#QBTimesheet') IS NOT NULL
                 BEGIN
                     DROP TABLE #QBTimesheet;
                 END;
             IF OBJECT_ID('Tempdb..#T') IS NOT NULL
                 BEGIN
                     DROP TABLE #T;
                 END;

             DECLARE @WeekDay VARCHAR(50), @AddressID INT= NULL, @PONo VARCHAR(20)= NULL, @CustomerMessage VARCHAR(1000)= NULL, @Memo VARCHAR(500)= NULL, @PaymetApplied DECIMAL(8, 2)= 0, @BalanceDue DECIMAL(8, 2)= 0, @CreatedAndModifiedBy INT= 0;
             
		   SET @WeekDay =
             (
                 SELECT Weekend
                 FROM FinanceClientMaster WITH (NOLOCK)
                 WHERE FinanceClientID = @ClientID
             );

             SELECT @AddressID = CAT.AddressID
             FROM FinanceSourceProsClientMapping Map1 WITH (NOLOCK)
                  LEFT JOIN FinanceClientMaster FCM WITH (NOLOCK) ON FCM.FinanceClientID = Map1.FinanceClientID
                  LEFT JOIN ClientMaster CM WITH (NOLOCK) ON Map1.CLIENTID = CM.ClientID
                  LEFT JOIN ClientAddressTxn CAT WITH (NOLOCK) ON CAT.CLIENTID = CM.ClientID
             WHERE Map1.FinanceClientID = @ClientID;

             SELECT @CreatedAndModifiedBy = @UserID
       

             DECLARE @Terms INT= NULL, @DiscountPercentage DECIMAL(8, 2)= 0, @DiscountType INT= 0, @IsPreApplied BIT= 0;

             SELECT @Terms = TermsDays,
                    @DiscountPercentage = DiscountPercentage,
                    @DiscountType = InvoiceDiscountID,
                    @IsPreApplied = IsPreApplied
             FROM ClientInvoiceConfigMaster
             WHERE ClientID = @ClientID;

             SELECT --YEAR(QBTW.QBTDated)
		   (Select [dbo].[UDF_GetYearByClientDate](@ClientID, QBTW.QBTDated)) AS [Year],
                    QB.QBTimesheetID,
                    QBTimesheetWorkedHoursID,
                    REPLACE(IsNULL(CMM.FirstName, ''), ' ', '')+' '+RTRIM(isnull(CMM.LastName, '')) AS EmployeeName,
                    QBTDated,
                    QBTHoursWorked,
                    FCM.ClientName,
                    QBTNotes,
                    --ISNULL(CEBR.EffectiveBillRate,0) As PayRate,
             (
                 SELECT TOP 1 ISNULL(CE.EffectiveBillRate, CB.EffectiveBillRate) EffectiveBillRate
                 FROM CandidateEffectiveBillRate CB WITH (NOLOCK)
                      LEFT JOIN CandidateEffectiveBillRateCommentTxn CE WITH (NOLOCK) ON CB.CandidateEffectiveBillRateID = CE.CandidateEffectiveBillRateID
                 WHERE cb.EmploymentMasterID = QB.EmploymentMasterID
                       AND (((QBTW.QBTPayRollTypeID IN(14, 15,18,20,21,22))
                       AND CB.QBTPayRollTypeID = 9)
                 OR ((QBTW.QBTPayRollTypeID NOT IN(14, 15,18,20,21,22))
                      AND CB.QBTPayRollTypeID = QBTW.QBTPayRollTypeID))
                 ORDER BY CASE
                              WHEN CAST(CE.EffectiveDate AS DATE) > CAST(QBTW.QBTDated AS DATE)
                              THEN CE.EffectiveDate
                          END ASC,
                          CASE
                              WHEN CAST(CE.EffectiveDate AS DATE) <    = CAST(QBTW.QBTDated AS DATE)
                              THEN CE.EffectiveDate
                          END DESC,CE.CreatedDate DESC
             ) AS PayRate,
                    QB.ClientID,
                    CAST(QBTHoursWorked * ISNULL(
                                                (
                                                    SELECT TOP 1 ISNULL(CE.EffectiveBillRate, CB.EffectiveBillRate) EffectiveBillRate
                                                    FROM CandidateEffectiveBillRate CB WITH (NOLOCK)
                                                         LEFT JOIN CandidateEffectiveBillRateCommentTxn CE WITH (NOLOCK) ON CB.CandidateEffectiveBillRateID = CE.CandidateEffectiveBillRateID
                                                    WHERE cb.EmploymentMasterID = QB.EmploymentMasterID
                                                          AND (((QBTW.QBTPayRollTypeID IN(14, 15,18,20,21,22))
                                                          AND CB.QBTPayRollTypeID = 9)
                                                    OR ((QBTW.QBTPayRollTypeID NOT IN(14, 15,18,20,21,22))
                                                         AND CB.QBTPayRollTypeID = QBTW.QBTPayRollTypeID))
                                                    ORDER BY CASE
                                                                 WHEN CAST(CE.EffectiveDate AS DATE) > CAST(QBTW.QBTDated AS DATE)
                                                                 THEN CE.EffectiveDate
                                                             END ASC,
                                                             CASE
                                                                 WHEN CAST(CE.EffectiveDate AS DATE) < = CAST(QBTW.QBTDated AS DATE)
                                                                 THEN CE.EffectiveDate
                                                             END DESC ,CE.CreatedDate DESC
                                                ), 0) AS DECIMAL(8, 2)) AS Amount,
                    QPTM.QBTPayRollTypeText,
                    QPTM.QBTPayRollTypeID,
             --WeekDates = (Select WeekDates from [dbo].Udf_GetWeeklyDatesByClient(QB.QBTYear , @ClientID, QB.QBTWeekNo)),
                    QB.QBTWeekNo,
                    QB.EmploymentMasterID,
				QBTW.ApprovedDate
             INTO #QBTimesheet
             FROM QBTimesheet QB WITH (NOLOCK)
                  INNER JOIN QBTimesheetWorkedHours QBTW ON QBTW.QBTimesheetID = QB.QBTimesheetID
                  INNER JOIN EmploymentMaster EMM WITH (NOLOCK) ON EMM.EmploymentMasterID = QB.EmploymentMasterID
                  INNER JOIN CandidateMaster CMM WITH (NOLOCK) ON CMM.CandidateID = EMM.CandidateID
                  INNER JOIN FinanceClientMaster FCM ON FCM.FinanceClientID = QB.ClientID
                  LEFT JOIN QBTPayRollTypeMaster QPTM ON QPTM.QBTPayRollTypeID = QBTW.QBTPayRollTypeID
             --     LEFT OUTER JOIN dbo.Split
             --(STUFF(
             --      (
             --          SELECT ','+CAST(QBTimesheetWorkedHoursID AS VARCHAR(100))
             --          FROM InvoiceDetail WITH (NOLOCK)
             --          WHERE InvoiceMasterID IN
             --          (
             --              SELECT InvoiceMasterID
             --              FROM InvoiceMaster WITH (NOLOCK)
             --              WHERE ClientID = @ClientID
             --          )
             --          FOR XML PATH('')
             --      ), 1, 1, ''), ','
             --) X ON X.Data = QBTW.QBTimesheetWorkedHoursID
             --INNER JOIN QBTimesheetApprovedTxn QBTA WITH(NOLOCK) ON QBTA.QBTimesheetID = QB.QBTimesheetID
             WHERE QB.ClientId = @ClientID
                   AND QBTW.QBTIsBillable = 1
                   AND QBTW.IsDeleted = 0
                   --AND X.Data IS NULL
			    AND (QB.IsInvoice IS NULL OR QB.IsInvoice = 0)
                   AND QBTHoursWorked > 0 
				   --AND CAST(QB.CreatedDate AS DATE) >= '2019-01-01'  -- Added By Shailesh Desai On 05 - Mar - 19 For Create Invoice After JAN - 2019
				   AND CAST(QBTW.QBTDated AS DATE) >= '2017-12-31'	-- Added By Shailesh Desai On 05 - Mar - 19 For Create Invoice After JAN - 2019
                   --AND QBTA.IsApproved = 1 
			    AND QBTW.FinanceTimeSheetStatusID in (1,2,3)

                   AND EXISTS
             (
                 SELECT 1
                 FROM CandidateEffectiveBillRate CBR WITH (NOLOCK)
                      INNER JOIN CandidateEffectiveBillRateCommentTxn CBRT WITH (NOLOCK) ON CBR.CandidateEffectiveBillRateID = CBRT.CandidateEffectiveBillRateID
                 WHERE EmploymentMasterID = QB.EmploymentMasterID
                       AND CBRT.IsStatus = 1
             )
             ORDER BY QBTW.QBTimesheetWorkedHoursID
             OPTION(MAXRECURSION 10000);
             SELECT [Year],
                    QBTimesheetID,
                    EmploymentMasterID,
                    QBTWeekNo,
                    COUNT(1) NoOfRecords,
                    ROW_NUMBER() OVER(ORDER BY [Year],
                                               EmploymentMasterID,
                                               QBTWeekNo) RowNo,
                    SUM(Amount) AS TotalNetAmount,
                    MAX(QBTDated) AS MaxDate
             INTO #T
             FROM #QBTimesheet
             ----WHERE QBTimesheetID IN(11073, 11074)
             GROUP BY [Year],
                      QBTimesheetID,
                      EmploymentMasterID,
                      QBTWeekNo;


             --SELECT * FROM #QBTimesheet where QBTimesheetID in (11073,11074)
             --SELECT * FROM #T 

             DECLARE @min INT= 1, @max INT= 0;
             SET @max =
             (
                 SELECT MAX(RowNo)
                 FROM #T
             );
             WHILE @min <= @max
                 BEGIN

                     DECLARE @InvoiceMasterID INT= 0, 
							  @InvoiceNo VARCHAR(20)= 0, 
							  @InvoiceDate DATETIME= GETDATE(), 
							  @TotalNetAmount DECIMAL(8, 2)= 0, 
							  @DiscountAmt DECIMAL(8, 2)= 0, 
							  @DueDate DATETIME= DATEADD(DAY, 
							  @Terms, GETDATE()), 
							  @QBTWeekNo INT= 0, @Year INT= 0, 
							  @QBTimesheetID INT= 0, 
							  @EmploymentMasterID INT= 0, 
							  @MaxDate DATETIME= NULL, 
							  @InvDetailType INVOICEDETAILTYPE;

                     IF OBJECT_ID('Tempdb..#AutoInvNo') IS NOT NULL
                         BEGIN
                             DROP TABLE #AutoInvNo;
                         END;

                     SELECT @TotalNetAmount = TotalNetAmount,
                            @DiscountAmt = CASE
                                               WHEN @IsPreApplied = 1
                                               THEN 0
                                               ELSE((TotalNetAmount * @DiscountPercentage) / 100)
                                           END,
                            @QBTWeekNo = QBTWeekNo,
                            @Year = [YEAR],
                            @EmploymentMasterID = EmploymentMasterID,
                            @QBTimesheetID = QBTimesheetID,
                            @MaxDate = MaxDate
                     FROM #T
                     WHERE RowNo = @min;

                     CREATE TABLE #AutoInvNo(InvNo VARCHAR(20));

                     INSERT INTO #AutoInvNo(InvNo)
                     EXEC [dbo].[usp_Get_InvoiceNo]
                          @ClientID = @ClientID,
                          @Date = @MaxDate;

                     SELECT @InvoiceNo = InvNo
                     FROM #AutoInvNo WITH (NOLOCK);

                     INSERT INTO @InvDetailType
                     ([ServicedDate],
                      [Quantity],
                      [ItemDescription],
                      [RatePerUnit],
                      [Amount],
                      [QBTimesheetWorkedHoursID],
                      [EmploymentMasterID],
                      [QBTPayRollTypeID],
                      [InvoiceDetailID]
                     )
                            SELECT QBT.QBTDated,
                                   CAST(QBT.QBTHoursWorked AS DECIMAL(8, 2)),
                                   CONCAT('Auto Invoice for candidate: ', QBT.EmployeeName),
                                   CAST(QBT.PayRate AS DECIMAL(8, 2)),
                                   CAST(QBT.[Amount] AS DECIMAL(8, 2)),
                                   QBT.[QBTimesheetWorkedHoursID],
                                   QBT.[EmploymentMasterID],
                                   QBT.[QBTPayRollTypeID],
                                   0
                            FROM #QBTimesheet QBT WITH (NOLOCK)
                            WHERE QBTWeekNo = @QBTWeekNo
                                  AND [Year] = @Year
                                  AND QBTimesheetID = @QBTimesheetID
                                  AND [EmploymentMasterID] = @EmploymentMasterID;
                     SET @BalanceDue = @TotalNetAmount - @DiscountAmt;

				   SELECT  @InvoiceDate = ISNULL(ApprovedDate, @MaxDate)
                            FROM #QBTimesheet QBT WITH (NOLOCK)
                            WHERE QBTWeekNo = @QBTWeekNo
                                  AND [Year] = @Year
                                  AND QBTimesheetID = @QBTimesheetID
                                  AND [EmploymentMasterID] = @EmploymentMasterID;

                     EXEC [dbo].[Usp_IU_InvoiceMaster]
                          @InvoiceMasterID = @InvoiceMasterID,
                          @InvoiceNo = @InvoiceNo,
                          @InvoiceDate = @InvoiceDate,
                          @PONo = NULL,
                          @ClientID = @ClientID,
                          @AddressID = @AddressID,
                          @CustomerMessage = NULL,
                          @Memo = NULL,
                          @TotalNetAmount = @TotalNetAmount,
                          @PaymetApplied = 0,
                          @BalanceDue = @BalanceDue,
                          @CreatedAndModifiedBy = @CreatedAndModifiedBy,
                          @Terms = @Terms,
                          @DiscountAmt = @DiscountAmt,
                          @DueDate = @DueDate,
                          @DiscountPercentage = @DiscountPercentage,
                          @DiscountType = @DiscountType,
						  @InvoiceModuleTypeID = 1,
                          @InvDetailType = @InvDetailType;

                     --SELECT  @InvoiceMasterID 
                     --	 ,@InvoiceNo	  
                     --	 ,@InvoiceDate
                     --	 ,@PONo	 
                     --	 ,@ClientID
                     --	 ,@AddressID	
                     --	 ,@CustomerMessage 
                     --	 ,@Memo	 
                     --	 ,@TotalNetAmount	
                     --	 ,@PaymetApplied	
                     --	 ,@BalanceDue	
                     --	 ,@CreatedAndModifiedBy	
                     --	 ,@Terms 
                     --	 ,@DiscountAmt 
                     --	 ,@DueDate	
                     --	 ,@DiscountPercentage  
                     --	 ,@DiscountType 
                     --SELECT *  FROM @InvDetailType 

                     DELETE FROM @InvDetailType;

                     SET @min = @min + 1;
                 END;

             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

