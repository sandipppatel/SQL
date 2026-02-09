----Declare @dt datetime = getdate()
----exec [usp_Get_InvoiceNo] 20,  @dt
 

CREATE PROCEDURE [usp_Get_InvoiceNo]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 01-11-2017
-- Description	: Get Generated Invoice No. based on Client. 
-- Parameters	: Exec [usp_Get_InvoiceNo] 7,'01/07/2018'
-- =============================================
--Declare 
	@ClientID INT = 0, 	
	@Date Varchar(50) = NULL -- '01/25/2017'
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  	
	Declare @InvoiceType INT = 1;

	Select @InvoiceType = InvoiceTypeID From FinanceClientMaster WHERE FinanceClientID = @ClientID
		
	DECLARE @ShortName VARCHAR(3) = '', @InvoiceNo VARCHAR(20) = '', @WeekEnd DATE = NULL, @INVNO VARCHAR(20) = '', @WK varchar(10) = ''
	SELECT @ShortName = ShortName, @WK = Weekend FROM FinanceClientMaster WHERE FinanceClientID = @ClientID
	DECLARE @StartDate DATE =DATEADD(wk, DATEDIFF(wk, 7, @Date) , 7), @EndDate  DATE =DATEADD(wk, DATEDIFF(wk, 5, @Date),6)
	
	--SELECT  @WeekEnd = DATEADD(DAY, nbr - 1, @StartDate) FROM    ( SELECT    ROW_NUMBER() OVER ( ORDER BY c.object_id ) AS Nbr
	--				  FROM      sys.columns c
	--				) nbrs WHERE   nbr - 1 <= DATEDIFF(DAY, @StartDate, @EndDate)
	--		 and DATENAME(dw,DATEADD(DAY, nbr - 1, @StartDate)) in (@WK)

	SELECT @WeekEnd =  Dateadd(day,(SELECT 7 - ID FROM DBO.UDF_GetClientStartWeekDays(@ClientID) Where DayName = DATENAME(WEEKDAY, @Date)),@Date)

	IF(@InvoiceType = 2)
		BEGIN
			SET @WeekEnd =  DATEADD(day,-1,DATEADD(mm, DATEDIFF(m,0,@Date)+1,0))
		END

	SELECT TOP 1 @InvoiceNo  = InvoiceNo FROM InvoiceMaster WHERE ClientID = @ClientID AND InvoiceModuleTypeID = 1 AND CHARINDEX(ISNULL(@ShortName,'') + REPLACE(CONVERT(VARCHAR, @WeekEnd, 110),'-',''),InvoiceNo)>=1 ORDER BY InvoiceMasterID DESC
	IF @InvoiceNo IS NULL OR @InvoiceNo = ''
		BEGIN
			SET @INVNO =  REPLACE(CONVERT(VARCHAR, @WeekEnd, 110),'-','') + '001'
		END
	ELSE IF @InvoiceNo IS NOT NULL
		BEGIN
			IF CONVERT(VARCHAR, LEFT(RIGHT(@InvoiceNo, 11), 8)) = REPLACE(CONVERT(VARCHAR, @WeekEnd, 110),'-','')
				BEGIN
					IF LEN(CONVERT(VARCHAR, Cast(RIGHT(@InvoiceNo, 11)as bigint) + 1)) = 10
						BEGIN
							SET @INVNO =  '0' + CONVERT(VARCHAR, Cast(RIGHT(@InvoiceNo, 11)as bigint) + 1)	
						END
					ELSE
						BEGIN
							SET @INVNO =  CONVERT(VARCHAR, Cast(RIGHT(@InvoiceNo, 11)as bigint) + 1)	
						END
				END
			ELSE 
				BEGIN
					SET @INVNO =  REPLACE(CONVERT(VARCHAR, @WeekEnd, 110),'-','') + '001'
				END 
		END 

	SELECT ISNULL(@ShortName,'') +  @INVNO AS InvNo

     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

