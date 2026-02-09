CREATE PROCEDURE [Usp_SC_IU_TimesheetByCandidate]
-- =============================================
-- Author      : Sunil Patel
-- Create date : 29th Nov 2022
-- Description : Insert or update QBTimesheet By Candidate
-- Example     : EXEC [Usp_SC_IU_TimesheetByCandidate] 
--               55,2191,9,'Update1',1,202,2,
--               '02:00,01:00,02:00,10:00,08:00,00:00,01:50',
--               2016,0
-- =============================================
/*
Changes history
Srno       Date         Updated By         desc
1         13-Jan-2026   Sandip Patel.      Week day wise dates are getting wrong when WeekNo 53 is passed. 
                                           So I have updated the 

*/
--DECLARE  
    @TimesheetID        INT = 0,
    @EmploymentMasterID INT = 0,
    @ClientID           INT = 0,
    @WeekNo             INT = 0,
    @Year               INT = 0,
    @IsDeleted          BIT = 0,
    @Userid             INT = 0,
    @IsApproved         BIT = 0,
    @IsSubmit           BIT = 0,
    @CompanyID          INT = 1,
    @TimeSheetTVP       TT_SC_TimesheetType READONLY
 AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;

        DECLARE @ID INT,
                @QBTDated VARCHAR(500) = NULL,
                @SAClientID INT = 0,
                @QBTYear int = 0;

        -- Get mapped client
        SELECT @SAClientID = FSCM.ClientID
        FROM FinanceSourceProsClientMapping FSCM WITH (NOLOCK)
        INNER JOIN FinanceClientMaster FCM WITH (NOLOCK)
            ON FCM.FinanceClientID = FSCM.FinanceClientID
        WHERE FCM.FinanceClientID = @ClientID;

        -- Week start/end calculation
        DECLARE @SNo INT = 0,
                @ENo INT = 6,
                @DayName VARCHAR(15) = '';

        DECLARE @QBTYearP INT = 0
			SET @QBTYear = @Year 
			IF @WeekNo = 53 
			BEGIN
				SET @QBTYearP = @QBTYear - 1
			END


        SET @DayName = (
            SELECT dayname
            FROM dbo.UDF_SC_GetClientStartWeekDays(@ClientID)
            WHERE ID = 1
        );

        IF @DayName = 'Saturday'
            SELECT @SNo = @SNo - 2, @ENo = @ENo - 2;
        ELSE IF @DayName = 'Sunday'
            SELECT @SNo = @SNo - 1, @ENo = @ENo - 1;
        ELSE IF @DayName = 'Monday'
            SELECT @SNo = @SNo, @ENo = @ENo;
        ELSE IF @DayName = 'Tuesday'
            SELECT @SNo = @SNo + 1, @ENo = @ENo + 1;
        ELSE IF @DayName = 'Wednesday'
            SELECT @SNo = @SNo + 2, @ENo = @ENo + 2;
        ELSE IF @DayName = 'Thursday'
            SELECT @SNo = @SNo + 3, @ENo = @ENo + 3;
        ELSE IF @DayName = 'Friday'
            SELECT @SNo = @SNo + 4, @ENo = @ENo + 4;

        DECLARE @StartDate DATE, @EndDate DATE;

        ;WITH CTE AS
        (
            SELECT
                DATEADD(WEEK, DATEDIFF(WEEK, 1, DATEADD(WK, number, STR(@Year) + '-01-01')), @SNo) AS StartDate,
                DATEADD(WEEK, DATEDIFF(WEEK, 1, DATEADD(WK, number, STR(@Year) + '-01-01')), @ENo) AS EndDate
            FROM (SELECT DISTINCT number FROM master.dbo.spt_values WHERE Name IS NULL) n
            WHERE DATEADD(WK, number, STR(@Year) + '-01-01') <= STR(@Year) + '-12-31'
        )
        SELECT @StartDate = StartDate, @EndDate = EndDate
        FROM CTE
         WHERE --YEAR(StartDate) = @QBTYear OR YEAR(EndDate) = @QBTYear
				 (
                    (@QBTYearP = 0 AND YEAR(StartDate) = @QBTYear OR Year(EndDate) = @QBTYear) 
					OR (@QBTYearP <> 0 AND YEAR(StartDate) = @QBTYearP OR Year(EndDate) = @QBTYearP)
                    )
					  AND CAST(LTRIM(STR(CASE
										WHEN 7-DATEPART(dw, DATEADD(dd, 1, DATEADD(yy, DATEDIFF(yy, 0, StartDate), 0))) < 2
										THEN DATEPART(wk, StartDate)
										ELSE DATEPART(wk, StartDate)
									 END)) AS INT) = @WeekNo;

        -- Build week dates
        DECLARE @tbl TABLE (ID INT, WeekDates DATETIME);

        INSERT INTO @tbl (ID, WeekDates)
        SELECT DATEPART(WEEKDAY, DATEADD(DAY, nbr - 1, @StartDate)),
               DATEADD(DAY, nbr - 1, @StartDate)
        FROM (SELECT ROW_NUMBER() OVER (ORDER BY c.object_id) AS nbr FROM sys.columns c) nbrs
        WHERE nbr - 1 <= DATEDIFF(DAY, @StartDate, @EndDate);

        --Select * from @tbl
       
        -- Insert or update QBTimesheet
        IF NOT EXISTS (
            SELECT 1
            FROM QBTimesheet WITH (NOLOCK)
            WHERE QBTWeekNo = @WeekNo
              AND QBTYear = @Year
              AND EmploymentMasterID = @EmploymentMasterID
        )
        BEGIN
            INSERT INTO dbo.QBTimesheet
            (
                EmploymentMasterID, ClientID, QBTWeekNo, QBTYear,
                CreatedBy, CreatedDate, IsSubmit, CompanyID
            )
            VALUES
            (
                @EmploymentMasterID, @ClientID, @WeekNo, @Year,
                @Userid, GETDATE(), @IsSubmit, @CompanyID
            );

            SET @ID = IDENT_CURRENT('QBTimesheet');

            IF @IsSubmit = 1
            BEGIN
                INSERT INTO dbo.QBTimesheetPendingTxn (QBTimesheetID, CreatedDate, CompanyID)
                VALUES (@ID, GETDATE(), @CompanyID);
            END;
        END
        ELSE
        BEGIN
            UPDATE dbo.QBTimesheet
            SET EmploymentMasterID = @EmploymentMasterID,
                ClientID = @ClientID,
                ModifiedBy = @Userid,
                ModifiedDate = GETDATE(),
                IsSubmit = @IsSubmit
            WHERE QBTWeekNo = @WeekNo
              AND QBTYear = @Year
              AND EmploymentMasterID = @EmploymentMasterID;

            SELECT @ID = QBTimesheetID
            FROM QBTimesheet WITH (NOLOCK)
            WHERE QBTWeekNo = @WeekNo
              AND QBTYear = @Year
              AND EmploymentMasterID = @EmploymentMasterID;

            IF @IsApproved <> 1 AND @IsSubmit = 1
            BEGIN
                INSERT INTO dbo.QBTimesheetPendingTxn (QBTimesheetID, CreatedDate, CompanyID)
                VALUES (@ID, GETDATE(), @CompanyID);
            END;

            IF @IsApproved = 1
            BEGIN
                EXEC Usp_IU_QBTimesheetApproved 0, @ID, @IsApproved, @Userid, @CompanyID;
            END;

            IF EXISTS (SELECT 1 FROM QBTimesheetRejectTxn WHERE QBTimesheetID = @ID)
            BEGIN
                UPDATE QBTimesheetRejectTxn SET IsReject = 0 WHERE QBTimesheetID = @ID;
            END;
        END;

        -- Insert/update worked hours
        IF @ID IS NOT NULL AND @ID <> 0
        BEGIN
            INSERT INTO dbo.QBTimesheetWorkedHours
            (
                QBTimesheetID, QBTDated, QBTHoursWorked,
                QBTPayRollTypeID, QBTNotes, QBTIsBillable,
                IsDeleted, CompanyID
            )
            SELECT
                @ID, WeekDates, Hours, PayRollTypeID,
                Notes, IsBillable, @IsDeleted, @CompanyID
            FROM @TimeSheetTVP tvp
            INNER JOIN @tbl tb ON tb.ID = tvp.ID
            WHERE tvp.PayRollTypeID NOT IN (
                SELECT QBTPayRollTypeID
                FROM QBTimesheetWorkedHours
                WHERE QBTimesheetID = @ID AND IsDeleted = 0
            );

            UPDATE dbo.QBTimesheetWorkedHours
            SET QBTHoursWorked = tvp.Hours,
                QBTNotes = tvp.Notes,
                QBTIsBillable = tvp.IsBillable,
                IsDeleted = @IsDeleted
            FROM QBTimesheetWorkedHours t
            INNER JOIN @tbl tb ON tb.WeekDates = t.QBTDated
            INNER JOIN @TimeSheetTVP tvp ON tvp.ID = tb.ID
            WHERE t.QBTimesheetID = @ID
              AND CAST(t.QBTDated AS DATE) = CAST(tb.WeekDates AS DATE)
              AND t.QBTPayRollTypeID = tvp.PayRollTypeID
              AND t.IsDeleted = 0;
        END;

         
        SELECT @ID;
        SET NOCOUNT OFF;
    END TRY
    BEGIN CATCH
        EXEC dbo.Usperrorhandling;
        SELECT 0;
    END CATCH;
END;

GO

