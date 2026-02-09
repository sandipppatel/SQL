
CREATE PROCEDURE [Usp_IU_financeClientMaster]
-- =============================================
-- Author: SHAILESH DESAI
-- Create date	: 27/May/2019
-- Description	: Insert or update Finance Client Master for individual
-- =============================================
	@ClientID INT = 0
	,@FinanceClientID INT = 0
	,@ClientName VARCHAR(100) = NULL	
	,@Weekend VARCHAR(100) = NULL	
	,@ShortName VARCHAR(100) = NULL	
	,@ClientPortalID INT=0	
	,@InvoiceTypeID INT=0
	,@OTMultiplier NUMERIC(18,2) = 0
	,@PayrateOTMultiplier NUMERIC(18,2) = 0	
	,@CompanyID TINYINT=NULL
	,@CreatedOrModifiedBy INT = 0
	,@PayrollTypeIDs VARCHAR(MAX) = NULL
	,@CandidateReminderDay VarChar(50) = NULL
	,@HMReminderDay Varchar(50) = NULL
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		
		IF (@ClientName <> '' AND @ClientName IS NOT NULL)
		BEGIN
			IF (NOT EXISTS (SELECT 1 FROM FinanceClientMaster WITH (NOLOCK)
							WHERE FinanceClientID = @FinanceClientID))
				BEGIN
					INSERT INTO [dbo].FinanceClientMaster (
						ClientName
						,Weekend
						,ShortName						
						,IsActive						
						,CreatedBy
						,CreatedDate
						,ClientPortalID
						,InvoiceTypeID
						,OTMultiplier
						,PayrateOTMultiplier					
						,CompanyID						
						)
					VALUES (
						RTRIM(LTRIM(@ClientName))
						,@Weekend
						,@ShortName
						,1
						,@CreatedOrModifiedBy
						,GETDATE()
						,@ClientPortalID
						,@InvoiceTypeID
						,@OTMultiplier
						,@PayrateOTMultiplier				
						,@CompanyID
						)

					SET @ID = IDENT_CURRENT('FinanceClientMaster')
				END
			ELSE
				BEGIN
					UPDATE [dbo].FinanceClientMaster
					SET ClientName = RTRIM(LTRIM(@ClientName))
						,Weekend = @Weekend
						,ShortName	 = @ShortName
						,ClientPortalID = @ClientPortalID
						,InvoiceTypeID = @InvoiceTypeID
						,OTMultiplier = @OTMultiplier
						,PayrateOTMultiplier = @PayrateOTMultiplier
						,ModifiedBy = @CreatedOrModifiedBy
						,ModifiedDate = GETDATE()
					WHERE FinanceClientID = @FinanceClientID

					SET @ID = 0

				END
		END

		IF(@ID <> 0)
			BEGIN
				
				Insert Into FinanceSourceProsClientMapping(
				FinanceClientID
				,ClientID
				,CompanyID
				)
				Values(
				@ID
				,@ClientID
				,@CompanyID
				)
				
			END

		IF(@FinanceClientID = 0)
			BEGIN
				SET @FinanceClientID = @ID;
			END

	DECLARE @min INT
    DECLARE @max INT
    DECLARE @PID INT
    DECLARE @tblID TABLE
        (
          rowId INT,
          PID INT
        )

    INSERT INTO @tblID 
    SELECT *
    FROM DelimitedSplit8K(@PayrollTypeIDs, ',')


	IF EXISTS(
            SELECT count(0)
            FROM ClientPayrollConfig With(Nolock)
            WHERE ClientID = @FinanceClientID              
          )
		  BEGIN
			DELETE FROM ClientPayrollConfig WHERE ClientID = @FinanceClientID
		  END


    SELECT @min = MIN(rowid), @max = MAX(rowid)
    FROM @tblID

    WHILE (@min <= @max)
      BEGIN
        SELECT @pID  = PID 
        FROM @tblID
        WHERE rowId = @min

		INSERT INTO ClientPayrollConfig(ClientID,QBTPayrollTypeID,CompanyID)
		VALUES(@FinanceClientID,@pID,@CompanyID)				
			
		SET @min = @min + 1
      END

	  IF NOT EXISTS(
            SELECT 1
            FROM ClientTimeSheetReminderConfig With(Nolock)
            WHERE ClientID = @FinanceClientID              
          )
		  BEGIN
			Insert Into ClientTimeSheetReminderConfig(ClientID,CandidatePendingTimeSheetReminderDay,HMApprovedTimeSheetReminderDay)
			VALUES(@FinanceClientID,@CandidateReminderDay,@HMReminderDay)
		  END
	ELSE
		BEGIN
			UPDATE ClientTimeSheetReminderConfig
			SET CandidatePendingTimeSheetReminderDay = @CandidateReminderDay,
			HMApprovedTimeSheetReminderDay = @HMReminderDay
			WHERE ClientID = @FinanceClientID
		END
    
		SELECT 1

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

