
CREATE PROCEDURE [dbo].[usp_RequirementInsertAndUpdate] 
/*
	Author		:	Nehal and Haresh and Nikita
	Created date:	31-Aug-2014
	Description	:	Insert or update the Requirement records in table...
 	Parameters	:	-----------  EXEC	 [dbo].[usp_RequirementInsertAndUpdate]

*/
(@RequirementID INT = 0,
@RequirementCode VARCHAR(150) = '',
@JobTitleID INT = 0,
@JobTypeID INT = 0,
@ClientID INT = 0,
@CategoryID INT = 0,
@PositionsOpened INT = 0,
@Slots INT = 0,
@RequirementOpenDate VARCHAR(20) = '',
@RequirementCloseTentativeDate VARCHAR(20) = '',
@RequirementDuration VARCHAR(100) = '',
@RequirementJobDescription VARCHAR(MAX) = '',
@ActualRequirement VARCHAR(MAX) = '',
@IsClientUpdated VARCHAR = '0',
@IsDeleted VARCHAR = '0',
@IsRequirementOpenDateASAP VARCHAR = '0',

--For Location
@Address1 VARCHAR(200) = '',
@Zipcode VARCHAR(6) = '',
--For Contract Type
@ContractTypeID INT = 0,

--For Hiring Manager
@ManagerIDs VARCHAR(MAX) = NULL,

--For Interview Dates
@InterviewStartDate VARCHAR(20) = '',
@InterviewEndDate VARCHAR(20) = '',

--For Marketing Note
@RequirementMarketingNoteText VARCHAR(MAX) = '',

--For Requirement Rate
@BillRateFromClient VARCHAR(10) = '',
@PayRateToCandidate VARCHAR(10) = '',
@PayRateTypeID INT = 0,

--For Shift Time
@RequirementShiftTimingFrom VARCHAR(8) = '',
@RequirementShiftTimingTo VARCHAR(8) = '',
@RequirementHoursPerWeek INT = 0,

--For Status
@StatusID INT = 0,

--For Update From Client
@RequirementUpdateClientText VARCHAR(MAX) = '',

--For User Txn
@RequirementManager INT = 0,
@TeamLead INT = 0,
@ResourceCoordinator INT = 0,
@AccountManager INT = 0,

--For Visa Status
@VisaID INT = 0)
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON

    --=========================================================================
    --Requirement Master
    DECLARE @openDate  DATETIME,
            @closeDate DATETIME
    DECLARE @pos  INT,
            @slot INT
    SET @pos = NULL
    SET @slot = NULL
    SET @openDate = NULL
    SET @closeDate = NULL

    IF (@RequirementOpenDate <> '')
      SET @openDate = CONVERT(DATETIME, @RequirementOpenDate, 101)

    IF (@RequirementCloseTentativeDate <> '')
      SET @closeDate = CONVERT(DATETIME, @RequirementCloseTentativeDate, 101)

    IF (@PositionsOpened <> 0)
      SET @pos = @PositionsOpened

    IF (@Slots <> 0)
      SET @slot = @Slots

    IF (@RequirementID = 0)
      BEGIN
        INSERT INTO RequirementMaster
            (
              RequirementCode,
              JobTitleID,
              JobTypeID,
              ClientID,
              CategoryID,
              PositionsOpened,
              Slots,
              RequirementOpenDate,
              RequirementCloseTentativeDate,
              RequirementDuration,
              RequirementJobDescription,
              ActualRequirement,
              IsClientUpdated,
              IsDeleted,
              IsRequirementOpenDateASAP
            )
        SELECT @RequirementCode,
               @JobTitleID,
               @JobTypeID,
               @ClientID,
               @CategoryID,
               @pos,
               @slot,
               @openDate,
               @closeDate,
               @RequirementDuration,
               @RequirementJobDescription,
               @ActualRequirement,
               CONVERT(BIT, @IsClientUpdated),
               CONVERT(BIT, @IsDeleted),
               CONVERT(BIT, @IsRequirementOpenDateASAP)

        SET @RequirementID = IDENT_CURRENT('RequirementMaster')

      END
    ELSE
      BEGIN
        UPDATE RequirementMaster
        SET RequirementCode = @RequirementCode,
            JobTitleID = @JobTitleID,
            JobTypeID = @JobTypeID,
            ClientID = @ClientID,
            CategoryID = @CategoryID,
            PositionsOpened = @pos,
            Slots = @slot,
            RequirementOpenDate = @openDate,
            RequirementCloseTentativeDate = @closeDate,
            RequirementDuration = @RequirementDuration,
            RequirementJobDescription = @RequirementJobDescription,
            ActualRequirement = @ActualRequirement,
            IsClientUpdated = CONVERT(BIT, @IsClientUpdated),
            IsDeleted = CONVERT(BIT, @IsDeleted),
            IsRequirementOpenDateASAP = CONVERT(BIT, @IsRequirementOpenDateASAP)
        WHERE RequirementID = @RequirementID
      END
--=========================================================================

    --=========================================================================
    --Requirement Location
    DECLARE @ZipcodeID INT
    DECLARE @AddressID INT
	    SET @ZipcodeID = NULL

    IF (@Zipcode <> '')
      BEGIN

        IF NOT EXISTS
          (
            SELECT *
            FROM RequirementLocation
            WHERE RequirementID = @RequirementID
          )
          BEGIN

            SELECT @ZipcodeID = ZIPCodeID
            FROM ZIPCodeMaster
            WHERE ZIPCode = @Zipcode

            IF (@ZipcodeID IS NOT NULL)
              BEGIN
                INSERT INTO AddressMaster
                    (
                      Address1,
                      ZIPCodeID
                    )
                SELECT @Address1,
                       @ZipcodeID

                SET @AddressID = IDENT_CURRENT('AddressMaster')

                INSERT INTO RequirementLocation
                    (
                      AddressID,
                      RequirementID
                    )
                SELECT @AddressID,
                       @RequirementID
              END

          END
        ELSE
          BEGIN
            SET @ZipcodeID = NULL

            SELECT @ZipcodeID = ZIPCodeID
            FROM ZIPCodeMaster
            WHERE ZIPCode = @Zipcode

            SELECT @AddressID = AddressID
            FROM AddressMaster
            WHERE AddressID
              IN
              (
                SELECT AddressID
                FROM RequirementLocation
                WHERE RequirementID = @RequirementID
              )

            IF (@ZipcodeID IS NOT NULL)
              BEGIN
                UPDATE AddressMaster
                SET Address1 = @Address1,
                    ZIPCodeID = @ZipcodeID
                WHERE AddressID = @AddressID
              END

          END

      END
--=========================================================================


    --=========================================================================
    --For Interview Dates
    SET @openDate = NULL
    SET @closeDate = NULL

    IF (@InterviewStartDate <> '')
      SET @openDate = CONVERT(DATETIME, @InterviewStartDate, 101)

    IF (@InterviewEndDate <> '')
      SET @closeDate = CONVERT(DATETIME, @InterviewEndDate, 101)

    IF (@InterviewStartDate <> ''
      OR @InterviewEndDate <> '')
      BEGIN

        IF NOT EXISTS
          (
            SELECT *
            FROM RequirementInterviewDates
            WHERE RequirementID = @RequirementID
          )
          BEGIN
            INSERT INTO RequirementInterviewDates
                (
                  InterviewStartDate,
                  InterviewEndDate,
                  RequirementID
                )
            SELECT @openDate,
                   @closeDate,
                   @RequirementID
          END
        ELSE
          BEGIN
            UPDATE RequirementInterviewDates
            SET InterviewStartDate = CONVERT(DATETIME, @InterviewStartDate, 101),
                InterviewEndDate = CONVERT(DATETIME, @InterviewEndDate, 101)
            WHERE RequirementID = @RequirementID
          END

      END
--=========================================================================

    --=========================================================================
    --Marketing Notes
    IF NOT EXISTS
      (
        SELECT *
        FROM RequirementMarketingNote
        WHERE RequirementID = @RequirementID
      )
      BEGIN
        INSERT INTO RequirementMarketingNote
            (
              RequirementMarketingNoteText,
              RequirementID
            )
        SELECT @RequirementMarketingNoteText,
               @RequirementID
      END
    ELSE
      BEGIN
        UPDATE RequirementMarketingNote
        SET RequirementMarketingNoteText = @RequirementMarketingNoteText
        WHERE RequirementID = @RequirementID
      END
--=========================================================================


    --=========================================================================
    --Requirement Rate
    DECLARE @BillRate NUMERIC(9, 2),
            @Payrate  NUMERIC(9, 2)
    SET @BillRate = NULL
    SET @Payrate = NULL

    IF (@BillRateFromClient <> '')
      SET @BillRate = CONVERT(NUMERIC(9, 2), @BillRateFromClient)

    IF (@PayRateToCandidate <> '')
      SET @Payrate = CONVERT(NUMERIC(9, 2), @PayRateToCandidate)

    IF (@BillRateFromClient <> ''
      OR @PayRateToCandidate <> '')
      BEGIN

        IF NOT EXISTS
          (
            SELECT *
            FROM RequirementRate
            WHERE RequirementID = @RequirementID
          )
          BEGIN
            INSERT INTO RequirementRate
                (
                  BillRateFromClient,
                  PayRateToCandidate,
                  PayRateTypeID,
                  RequirementID
                )
            SELECT @BillRate,
                   @Payrate,
                   @PayRateTypeID,
                   @RequirementID
          END
        ELSE
          BEGIN
            UPDATE RequirementRate
            SET BillRateFromClient = @BillRate,
                PayRateToCandidate = @Payrate,
                PayRateTypeID = @PayRateTypeID
            WHERE RequirementID = @RequirementID
          END

      END
--======================================================================

    --=========================================================================
    --For Requirement Shift Timing	
    IF NOT EXISTS
      (
        SELECT *
        FROM RequirementShiftTimings
        WHERE RequirementID = @RequirementID
      )
      BEGIN
        INSERT INTO RequirementShiftTimings
            (
              RequirementShiftTimingFrom,
              RequirementShiftTimingTo,
              RequirementHoursPerWeek,
              RequirementID
            )
        SELECT @RequirementShiftTimingFrom,
               @RequirementShiftTimingTo,
               @RequirementHoursPerWeek,
               @RequirementID
      END
    ELSE
      BEGIN
        UPDATE RequirementShiftTimings
        SET RequirementShiftTimingFrom = @RequirementShiftTimingFrom,
            RequirementShiftTimingTo = @RequirementShiftTimingTo,
            RequirementHoursPerWeek = @RequirementHoursPerWeek
        WHERE RequirementID = @RequirementID
      END
--=========================================================================

    --=========================================================================
    --For Requirement Status
    IF (@StatusID <> 0)
      BEGIN

        IF NOT EXISTS
          (
            SELECT *
            FROM RequirementStatusTxn
            WHERE RequirementID = @RequirementID
          )
          BEGIN
            INSERT INTO RequirementStatusTxn
                (
                  StatusID,
                  ModifiedStatusDate,
                  RequirementID
                )
            SELECT @StatusID,
                   GETDATE(),
                   @RequirementID
          END
        ELSE
          BEGIN
            UPDATE RequirementStatusTxn
            SET StatusID = @StatusID,
                ModifiedStatusDate = GETDATE()
            WHERE RequirementID = @RequirementID
          END

      END
--=========================================================================

    --=========================================================================
    --Requirement Update Client
    IF (@IsClientUpdated = 1)
      BEGIN

        IF NOT EXISTS
          (
            SELECT *
            FROM RequirementUpdateClient
            WHERE RequirementID = @RequirementID
          )
          BEGIN
            INSERT INTO RequirementUpdateClient
                (
                  RequirementUpdateClientText,
                  RequirementID
                )
            SELECT @RequirementUpdateClientText,
                   @RequirementID
          END
        ELSE
          BEGIN
            UPDATE RequirementUpdateClient
            SET RequirementUpdateClientText = @RequirementUpdateClientText
            WHERE RequirementID = @RequirementID
          END

      END
--=========================================================================

    --=========================================================================
    --Requirement Visa
    IF (@VisaID <> 0)
      BEGIN

        IF NOT EXISTS
          (
            SELECT *
            FROM RequirementVisa
            WHERE RequirementID = @RequirementID
          )
          BEGIN
            INSERT INTO RequirementVisa
                (
                  VisaID,
                  RequirementID
                )
            SELECT @VisaID,
                   @RequirementID
          END
        ELSE
          BEGIN
            UPDATE RequirementVisa
            SET VisaID = @VisaID
            WHERE RequirementID = @RequirementID
          END

      END
--=========================================================================

    --=========================================================================
    --Requirement User Txn
    IF NOT EXISTS
      (
        SELECT *
        FROM RequirementUserTxn WITH(NOLOCK)
        WHERE RequirementID = @RequirementID
      )
      BEGIN
        INSERT INTO RequirementUserTxn
            (
              RequirementManager,
              TeamLead,
              ResourceCoordinator,
              AccountManager,
              RequirementID
            )
        SELECT @RequirementManager,
               @TeamLead,
               @ResourceCoordinator,
               @AccountManager,
               @RequirementID
      END
    ELSE
      BEGIN
        UPDATE RequirementUserTxn
        SET RequirementManager = @RequirementManager,
            TeamLead = @TeamLead,
            ResourceCoordinator = @ResourceCoordinator,
            AccountManager = @AccountManager
        WHERE RequirementID = @RequirementID
      END
--=========================================================================

    --=========================================================================
    --For Requirement Hiring Manager
    SET @ManagerIDs = SUBSTRING(@ManagerIDs, 0, LEN(@ManagerIDs))
    DECLARE @min INT
    DECLARE @max INT
    DECLARE @HiringManagerID INT
    DECLARE @tblhiringmanager TABLE
        (
          rowId INT,
          hiringid INT
        )

    INSERT INTO @tblhiringmanager
    SELECT *
    FROM DelimitedSplit8K(@ManagerIDs, ',')

    SELECT @min = MIN(rowid),@max = MAX(rowid)
    FROM @tblhiringmanager

    DELETE FROM RequirementHiringManagerTxn
    WHERE RequirementID = @RequirementID
      AND ClientHiringManagerID NOT IN
      (
        SELECT hiringID
        FROM @tblhiringmanager
      )

    WHILE (@min <= @max)
      BEGIN
        SELECT @HiringManagerID = hiringID
        FROM @tblhiringmanager
        WHERE rowId = @min

        IF NOT EXISTS
          (
            SELECT *
            FROM RequirementHiringManagerTxn  WITH(NOLOCK)
            WHERE ClientHiringManagerID = @HiringManagerID
              AND RequirementID = @RequirementID
          )
          BEGIN
            INSERT INTO RequirementHiringManagerTxn (ClientHiringManagerID,RequirementID)
            SELECT @HiringManagerID,
                   @RequirementID
          END

        SET @min = @min + 1
      END
    --END OF Requirement Hiring Manager
    --=========================================================================
    SELECT @RequirementID AS SUCCESS


    SET NOCOUNT OFF
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;

END

GO

