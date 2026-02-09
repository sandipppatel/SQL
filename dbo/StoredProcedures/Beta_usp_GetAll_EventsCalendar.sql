    
CREATE PROCEDURE [dbo].[Beta_usp_GetAll_EventsCalendar]
    -- =============================================
    -- Author      : Haresh Kyada
    -- Create date : 12/11/2018
    -- Description : Get all of Event details for display in calendar
    -- EXEC [dbo].[Beta_usp_GetAll_EventsCalendar] NULL,NULL,1081,1
    -- =============================================
    /*
    Update History :-
    ------------------------------------------------------------------------------------------------
    SrNo.         UpdatedDate  UpdatedBy  Description
    1.            08-SEPT-2025 Haresh Kyada RangamWorks Group policy apply for role a
    */
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @UserID INT = NULL,
    @CompanyID INT = NULL
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON

        DECLARE @Inhouse INT = 0;
        DECLARE @InHouseClientID INT = 110,
                @CheckPermissionID INT = 0,
                @PermissionID INT;

        -- Get Inhouse access permission ID for the user
        SELECT @Inhouse = UM.PermissionID
        FROM Permission P WITH (NOLOCK)
            INNER JOIN UserPermission UM WITH (NOLOCK)
                ON UM.PermissionID = P.PermissionID
        WHERE PermissionDescription = 'HumanResource-IsInHouseAccess'
          AND UM.UserID = @UserID;

        -- Get the RangamWorks-Groups AppConfig KeyValue
        SELECT @CheckPermissionID = KeyValue
        FROM AppConfig WITH (NOLOCK)
        WHERE KeyText = 'RangamWorks-Groups';

        -- Check if the user has the RangamWorks-Groups permission
        SELECT @PermissionID = PermissionID
        FROM UserPermission WITH (NOLOCK)
        WHERE UserID = @UserID
          AND PermissionID = @CheckPermissionID;

        SET @PermissionID = ISNULL(@PermissionID, 0);

        -- Determine the user's RoleID, prioritizing non-system admin roles
        DECLARE @RoleID INT;
        SELECT @RoleID = RoleID
        FROM UserRoles WITH (NOLOCK)
        WHERE UserID = @UserID
          AND RoleID IN (1);

        IF @RoleID <> 1
        BEGIN
            SELECT @RoleID = RoleID
            FROM UserRoles WITH (NOLOCK)
            WHERE UserID = @UserID
              AND RoleID NOT IN (14, 10, 8);
        END
        ELSE
        BEGIN
            SELECT @RoleID = RoleID
            FROM UserMaster WITH (NOLOCK)
            WHERE UserID = @UserID;
        END

        -- Set default date range if @StartDate is NULL
        IF @StartDate IS NULL
        BEGIN
            -- Set StartDate to the first day of the month 50 months ago
            SET @StartDate = DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE() - 50), 0);
            -- Set EndDate to the last second of the month 12 months from now
            SET @EndDate = DATEADD(SECOND, -1, DATEADD(MONTH, 12, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0)));
        END

        -- Adjust @StartDate to the start of the week (Sunday)
        SET @StartDate = CAST(DATEADD(day, 1 - DATEPART(weekday, CAST(@StartDate AS DATE)), CAST(@StartDate AS DATE)) AS date);
        -- Adjust @EndDate to the end of the week (Saturday)
        SET @EndDate = CAST(DATEADD(day, 7 - DATEPART(weekday, CAST(@EndDate AS DATE)), CAST(@EndDate AS DATE)) AS date);

        -- Main Query to retrieve calendar events
        SELECT EC.EventsCalendarID,
               Subject,
               Description,
               StartDate = FORMAT(DATEADD(day, DATEDIFF(day, 0, StartDate), CAST(StartTime AS DATETIME)), 'MM/dd/yyyy hh:mm tt'),
               EndDate = FORMAT(DATEADD(day, DATEDIFF(day, 0, EndDate), CAST(EndTime AS DATETIME)), 'MM/dd/yyyy hh:mm tt'),
               ThemeColor = CASE
                                WHEN EF.FollowUpTypeID = 2
                                THEN
                                    CASE
                                        WHEN ClubID = 1 THEN '#8e44ad'
                                        WHEN ClubID = 2 THEN '#f39c12'
                                        WHEN ClubID = 3 THEN '#27ae60'
                                        WHEN ClubID = 4 THEN '#f39c12'
                                        ELSE ThemeColor
                                    END
                                ELSE ThemeColor
                            END,
               IsFullDay,
               Ec.CreatedBy,
               EC.CompanyID,
               EF.SelectionID,
               FollowUpTypeID = CASE
                                    WHEN EF.FollowUpTypeID = 10 THEN EF.FollowUpTypeID
                                    ELSE
                                        CASE
                                            WHEN @RoleID > 0 THEN EF.FollowUpTypeID
                                            ELSE 0
                                        END
                                END,
               CF.FollowUpID,
               FTM.FollowUpTypeText
        FROM EventsCalendar EC WITH (NOLOCK)
            LEFT JOIN EventsFollowUp EF WITH (NOLOCK)
                ON EF.EventsCalendarID = EC.EventsCalendarID
            LEFT JOIN FollowUpTypeMaster FTM WITH (NOLOCK)
                ON FTM.FollowUpTypeID = EF.FollowUpTypeID
            LEFT JOIN Selection Ss WITH (NOLOCK)
                ON Ss.SelectionID = EF.SelectionID
            LEFT JOIN RequirementMaster RM WITH (NOLOCK)
                ON RM.RequirementID = Ss.RequirementID
            LEFT JOIN CategoryMAster cat WITH (NOLOCK)
                ON cat.CategoryID = RM.CategoryID
            LEFT JOIN CandidateFollowUp CF WITH (NOLOCK)
                ON CF.SelectionID = EF.SelectionID
                   AND CF.FollowUpTypeID = EF.FollowUpTypeID
        WHERE EC.CompanyID = @CompanyID
          -- Apply Inhouse access policy
          AND (
                (@Inhouse > 0)
                OR (
                    @Inhouse = 0
                    AND (
                        RM.RequirementID IS NULL
                        OR RM.ClientID <> @InHouseClientID
                        OR RM.RequirementID IN (
                            SELECT RequirementID
                            FROM RequirementAssignTxn a
                            WHERE a.RequirementID = RM.RequirementID
                              AND a.UserID = @UserID
                              AND a.IsRequirementAssignedActive = 1
                            UNION
                            SELECT RequirementID
                            FROM RequirementUserTxn a
                            WHERE a.RequirementID = RM.RequirementID
                              AND a.TeamLead = @UserID
                            UNION
                            SELECT RequirementID
                            FROM RequirementUserTxn a
                            WHERE a.RequirementID = RM.RequirementID
                              AND a.AccountManager = @UserID
                        )
                    )
                )
              )
          -- Filter by date range
          AND ec.StartDate BETWEEN @StartDate AND @EndDate
          -- Filter for non-recurring events or the parent of recurring events
          AND (
                (EC.ParentEventsCalendarID IS NOT NULL AND EC.IsRecurring = 1)
                OR (EC.IsRecurring = 0 AND EC.ParentEventsCalendarID IS NULL)
              )
          -- Filter by user access/creation
          AND (
                (
                    (@RoleID <> 1 AND (EC.CreatedBy IN (@UserID)))
                    OR (@RoleID IN (1, 5, 6, 17) AND (EC.CreatedBy IN (@UserID, 55)))
                )
                OR EXISTS (
                    SELECT 1
                    FROM EventsInvitation EVT WITH (NOLOCK)
                    WHERE EVT.EventsCalendarID IN (EC.EventsCalendarID, EC.ParentEventsCalendarID)
                      AND EVT.UserID = @UserID
                )
              )
          -- Apply RangamWorks-Groups candidate visibility policy
          AND (
                -- Case 1: Login user PermissionID = 0 (Can only see non-RangamWorks-Group candidates/events)
                (@PermissionID = 0
                    AND (
                        (Ss.CandidateID IS NULL
                            AND NOT EXISTS (
                                SELECT 1
                                FROM UserPermission UP WITH (NOLOCK)
                                WHERE UP.UserID = EC.CreatedBy
                                  AND UP.PermissionID = @CheckPermissionID
                            )
                        )
                        OR
                        (Ss.CandidateID IS NOT NULL
                            AND NOT EXISTS (
                                SELECT 1
                                FROM CandidateRangamworksTxn cr WITH (NOLOCK)
                                WHERE cr.CompanyID = Ss.CompanyID
                                  AND cr.CandidateID = Ss.CandidateID
                            )
                        )
                    )
                )
                OR
                -- Case 2: Login user PermissionID > 0 (Can only see RangamWorks-Group candidates/events)
                (@PermissionID > 0
                    AND (
                        (Ss.CandidateID IS NULL
                            AND EXISTS (
                                SELECT 1
                                FROM UserPermission UP WITH (NOLOCK)
                                WHERE UP.UserID = EC.CreatedBy
                                  AND UP.PermissionID = @CheckPermissionID
                            )
                        )
                        OR
                        (Ss.CandidateID IS NOT NULL
                            AND EXISTS (
                                SELECT 1
                                FROM CandidateRangamworksTxn cr WITH (NOLOCK)
                                WHERE cr.CompanyID = Ss.CompanyID
                                  AND cr.CandidateID = Ss.CandidateID
                            )
                        )
                    )
                )
              )
        ORDER BY EC.EventsCalendarID ASC

        SET NOCOUNT OFF
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling
    END CATCH;
END

GO

