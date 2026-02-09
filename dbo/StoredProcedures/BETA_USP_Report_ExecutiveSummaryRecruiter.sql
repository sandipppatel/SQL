
CREATE PROCEDURE [dbo].[BETA_USP_Report_ExecutiveSummaryRecruiter]
@CompanyID INT=1, 
@Type INT=0, 
@StartDate DATETIME=NULL, 
@EndDate DATETIME=NULL, 
@UserID INT=NULL
--Srno.			UpdatedBy				UpadatedOn							Comment
--1.			Brijesh					24-Apr-2025							Added usercompanytxn and ClientAccountType to get users and data @CompanyID wise
AS
BEGIN
    BEGIN TRY
        SET @EndDate = DATEADD(ms, 86399997, @EndDate);
        SET NOCOUNT ON;
        IF Object_id('tempdb..#UserByLocation') IS NOT NULL
            BEGIN
                DROP TABLE #UserByLocation;
            END
        IF Object_id('tempdb..#ClientAccountRequirment') IS NOT NULL
            BEGIN
                DROP TABLE #ClientAccountRequirment;
            END
        IF Object_id('tempdb..#CurrClientSummary') IS NOT NULL
            BEGIN
                DROP TABLE #CurrClientSummary;
            END
        IF Object_id('tempdb..#UserList') IS NOT NULL
            BEGIN
                DROP TABLE #UserList;
            END
        CREATE TABLE #CurrClientSummary (
            ID              INT      IDENTITY (1, 1),
            UserID          INT     ,
            TotalJobs       INT     ,
            TotalSubmission INT     ,
            TotalInterview  INT     ,
            TotalHired      INT     ,
            StartDate       DATETIME,
            EndDate         DATETIME
        );
        IF Object_id('tempdb..#PrvClientSummary') IS NOT NULL
            BEGIN
                DROP TABLE #PrvClientSummary;
            END
        CREATE TABLE #PrvClientSummary (
            ID              INT      IDENTITY (1, 1),
            UserID          INT     ,
            TotalJobs       INT     ,
            TotalSubmission INT     ,
            TotalInterview  INT     ,
            TotalHired      INT     ,
            StartDate       DATETIME,
            EndDate         DATETIME
        );
        IF @Type IN (1, 2)
            BEGIN
                SET @Type = 1;
            END
        ELSE
            IF @Type IN (3, 4)
                BEGIN
                    SET @Type = 2;
                END
            ELSE
                IF @Type IN (5, 6)
                    BEGIN
                        SET @Type = 3;
                    END
                ELSE
                    IF @Type IN (7, 8)
                        BEGIN
                            SET @Type = 4;
                        END
                    ELSE
                        IF @Type IN (9, 10)
                            BEGIN
                                SET @Type = 5;
                            END
                        ELSE
                            BEGIN
                                SET @Type = 0;
                            END
        IF @StartDate IS NULL
            BEGIN
                SET @StartDate = GETDATE();
                SET @EndDate = GETDATE();
            END
        IF @UserID = 0
            SET @UserID = NULL;
        CREATE TABLE #ClientAccountRequirment (
            RequirementID INT
        );
        CREATE TABLE #UserByLocation (
            UserID INT
        );
        CREATE TABLE #UserList (
            UserID INT
        );
        INSERT INTO #UserByLocation
        SELECT UM.UserID
        FROM   UserMaster AS UM WITH (NOLOCK)
		INNER JOIN (
          SELECT   userid, uct.companyid
          FROM     usercompanytxn uct WITH (nolock)
          WHERE    companyid = @CompanyID
          GROUP BY userid, companyid ) uct  ON uct.userid = um.userid;

        INSERT INTO #ClientAccountRequirment
        SELECT rm.RequirementID
        FROM   RequirementMaster AS RM WITH (NOLOCK)
               INNER JOIN
               ClientMaster AS CLIENT WITH (NOLOCK)
               ON RM.ClientID = CLIENT.ClientID
			   INNER JOIN
               ClientAccountType AS ctype WITH (NOLOCK)
               ON ctype.ClientAccountTypeID = CLIENT.ClientAccountTypeID
        WHERE  ctype.CompanyID = @CompanyID;

        CREATE NONCLUSTERED INDEX [IX_ClientAccountRequirment_ReqID]
            ON #ClientAccountRequirment([RequirementID]);
        INSERT INTO #UserList (UserId)
        SELECT DISTINCT UM.UserId
        FROM   RequirementMaster AS RM WITH (NOLOCK)
               INNER JOIN
               RequirementAssignTxn AS RAT WITH (NOLOCK)
               ON RAT.RequirementID = RM.RequirementID
               INNER JOIN
               UserMaster AS UM WITH (NOLOCK)
               ON UM.USERID = RAT.UserID
        WHERE  UM.RoleID IN (2, 8, 28, 35, 36, 13, 14)
               AND CAST (RAT.RequirementAssignDate AS DATE) BETWEEN CAST (@StartDate AS DATE) AND CAST (@EndDate AS DATE)
        UNION
        SELECT MS.UserID
        FROM   MultipleSelection AS MS WITH (NOLOCK)
               INNER JOIN
               dbo.SingleSelection AS SS WITH (NOLOCK)
               ON SS.SelectionID = MS.SelectionID
               INNER JOIN
               dbo.SubmissionTXN AS ST WITH (NOLOCK)
               ON ST.MultipleSelectionID = MS.MultipleSelectionID
               INNER JOIN
               dbo.SubmissionMaster AS SM WITH (NOLOCK)
               ON SM.SubmissionID = ST.SubmissionID
               INNER JOIN
               UserMaster AS UM WITH (NOLOCK)
               ON um.UserID = Ms.UserID
               INNER JOIN
               Selection AS S WITH (NOLOCK)
               ON S.SelectionID = MS.SelectionID
               INNER JOIN
               #ClientAccountRequirment AS CAR WITH (NOLOCK)
               ON CAR.RequirementID = S.RequirementID
               INNER JOIN
               #UserByLocation AS UL WITH (NOLOCK)
               ON UL.UserID = UM.UserID
               INNER JOIN
               RequirementMaster AS RM WITH (NOLOCK)
               ON s.RequirementID = RM.RequirementID
        WHERE  Ms.CompanyID = @CompanyID
               AND MS.ActionTaken = 3
               AND SM.SubmissionStatus = 2
               AND SS.ActionID >= 3
               AND MS.ActionTakenDate BETWEEN @StartDate AND @EndDate
        UNION
        SELECT UM1.UserId
        FROM   dbo.MultipleSelection AS MS WITH (NOLOCK)
               INNER JOIN
               dbo.Selection AS S WITH (NOLOCK)
               ON S.SelectionID = MS.SelectionID
               INNER JOIN
               dbo.SingleSelection AS SS WITH (NOLOCK)
               ON SS.SelectionID = S.SelectionID
               INNER JOIN
               dbo.InterviewTXN AS IT WITH (NOLOCK)
               ON IT.MultipleSelectionID = MS.MultipleSelectionID
               INNER JOIN
               dbo.InterviewMaster AS IM WITH (NOLOCK)
               ON IT.InterviewID = IM.InterviewID
               INNER JOIN
               UserMaster AS UM WITH (NOLOCK)
               ON um.UserID = Ms.UserID
               INNER JOIN
               #ClientAccountRequirment AS CAR WITH (NOLOCK)
               ON CAR.RequirementID = S.RequirementID
               INNER JOIN
               RequirementMaster AS RM WITH (NOLOCK)
               ON s.RequirementID = RM.RequirementID
               INNER JOIN
               #UserByLocation AS UL WITH (NOLOCK)
               ON UL.UserID = UM.UserID
               INNER JOIN
               MultipleSelection AS MS1 WITH (NOLOCK)
               ON MS1.SelectionID = S.SelectionID
                  AND MS1.ActionTaken = 3
               INNER JOIN
               UserMaster AS UM1 WITH (NOLOCK)
               ON UM1.USERID = MS1.UserID
        WHERE  Ms.CompanyID = @CompanyID
               AND MS.ActionTaken >= 5
               AND (MS.ActionTaken NOT IN (8, 9, 10))
               AND MS.ActionTakenDate BETWEEN @StartDate AND @EndDate
        UNION
        SELECT UM1.UserId
        FROM   dbo.Selection AS S WITH (NOLOCK)
               INNER JOIN
               dbo.SingleSelection AS SS WITH (NOLOCK)
               ON SS.SelectionID = S.SelectionID
               INNER JOIN
               dbo.MultipleSelection AS MS WITH (NOLOCK)
               ON S.SelectionID = MS.SelectionID
               INNER JOIN
               DBO.RequirementMaster AS RM WITH (NOLOCK)
               ON S.RequirementID = RM.RequirementID
               INNER JOIN
               dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK)
               ON OAT.MultipleSelectionID = MS.MultipleSelectionID
               INNER JOIN
               dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK)
               ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
               INNER JOIN
               UserMaster AS UM WITH (NOLOCK)
               ON um.UserID = Ms.UserID
               INNER JOIN
               EmploymentOfferAcceptedTXN AS EOATXN WITH (NOLOCK)
               ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
               LEFT OUTER JOIN
               EmploymentProjectStatusDetail AS EPSD WITH (NOLOCK)
               ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
               LEFT OUTER JOIN
               Employment AS E WITH (NOLOCK)
               ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
               INNER JOIN
               #ClientAccountRequirment AS CAR WITH (NOLOCK)
               ON CAR.RequirementID = S.RequirementID
               INNER JOIN
               #UserByLocation AS UL WITH (NOLOCK)
               ON UL.UserID = UM.UserID
               INNER JOIN
               MultipleSelection AS MS1 WITH (NOLOCK)
               ON MS1.SelectionID = S.SelectionID
                  AND MS1.ActionTaken = 3
               INNER JOIN
               UserMaster AS UM1 WITH (NOLOCK)
               ON UM1.USERID = MS1.UserID
        WHERE  SS.CompanyID = @CompanyID
               AND SS.ActionID = 7
               AND Ms.actionTaken = 7
               AND OAM.HiringStatusID = 2
               AND isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate) BETWEEN @StartDate AND @EndDate
               AND RM.ClientID <> 110;
        DECLARE @Submission AS INT, @Interview AS INT, @Hired AS INT, @RequirementCount AS INT;
        INSERT INTO #CurrClientSummary (UserID, TotalJobs, TotalSubmission, TotalInterview, TotalHired, StartDate, EndDate)
        SELECT UL.UserID,
               CurrReq.TotalJobs,
               CurrSub.TotalSubmission,
               CurrInt.TotalInterview,
               CurrHire.TotalHired,
               @startDate AS StartDate,
               @EndDate AS EndDate
        FROM   #UserList AS UL
               LEFT OUTER JOIN
               (SELECT   UM.UserId,
                         COUNT(RM.RequirementID) AS 'TotalJobs'
                FROM     RequirementMaster AS RM WITH (NOLOCK)
                         INNER JOIN
                         RequirementAssignTxn AS RAT WITH (NOLOCK)
                         ON RAT.RequirementID = RM.RequirementID
                         INNER JOIN
                         UserMaster AS UM WITH (NOLOCK)
                         ON UM.USERID = RAT.UserID
                         INNER JOIN
                         #UserByLocation AS UL WITH (NOLOCK)
                         ON UL.UserID = UM.UserID
                WHERE    UM.RoleID IN (2, 8, 28, 35, 36, 13, 14)
                         AND CAST (RAT.RequirementAssignDate AS DATE) BETWEEN CAST (@StartDate AS DATE) AND CAST (@EndDate AS DATE)
                GROUP BY UM.UserId) AS CurrReq
               ON UL.UserID = CurrReq.UserID
               LEFT OUTER JOIN
               (SELECT   MS.UserID,
                         COUNT(RM.RequirementID) AS 'TotalSubmission'
                FROM     MultipleSelection AS MS WITH (NOLOCK)
                         INNER JOIN
                         dbo.SingleSelection AS SS WITH (NOLOCK)
                         ON SS.SelectionID = MS.SelectionID
                         INNER JOIN
                         dbo.SubmissionTXN AS ST WITH (NOLOCK)
                         ON ST.MultipleSelectionID = MS.MultipleSelectionID
                         INNER JOIN
                         dbo.SubmissionMaster AS SM WITH (NOLOCK)
                         ON SM.SubmissionID = ST.SubmissionID
                         INNER JOIN
                         UserMaster AS UM WITH (NOLOCK)
                         ON um.UserID = Ms.UserID
                         INNER JOIN
                         Selection AS S WITH (NOLOCK)
                         ON S.SelectionID = MS.SelectionID
                         INNER JOIN
                         #ClientAccountRequirment AS CAR WITH (NOLOCK)
                         ON CAR.RequirementID = S.RequirementID
                         INNER JOIN
                         #UserByLocation AS UL WITH (NOLOCK)
                         ON UL.UserID = UM.UserID
                         INNER JOIN
                         RequirementMaster AS RM WITH (NOLOCK)
                         ON s.RequirementID = RM.RequirementID
                WHERE    Ms.CompanyID = @CompanyID
                         AND MS.ActionTaken = 3
                         AND SM.SubmissionStatus = 2
                         AND SS.ActionID >= 3
                         AND MS.ActionTakenDate BETWEEN @StartDate AND @EndDate
                GROUP BY MS.UserId) AS CurrSub
               ON UL.UserID = CurrSub.UserID
               LEFT OUTER JOIN
               (SELECT   UM1.UserId,
                         COUNT(RM.RequirementID) AS 'TotalInterview'
                FROM     dbo.MultipleSelection AS MS WITH (NOLOCK)
                         INNER JOIN
                         dbo.Selection AS S WITH (NOLOCK)
                         ON S.SelectionID = MS.SelectionID
                         INNER JOIN
                         dbo.SingleSelection AS SS WITH (NOLOCK)
                         ON SS.SelectionID = S.SelectionID
                         INNER JOIN
                         dbo.InterviewTXN AS IT WITH (NOLOCK)
                         ON IT.MultipleSelectionID = MS.MultipleSelectionID
                         INNER JOIN
                         dbo.InterviewMaster AS IM WITH (NOLOCK)
                         ON IT.InterviewID = IM.InterviewID
                         INNER JOIN
                         UserMaster AS UM WITH (NOLOCK)
                         ON um.UserID = Ms.UserID
                         INNER JOIN
                         #ClientAccountRequirment AS CAR WITH (NOLOCK)
                         ON CAR.RequirementID = S.RequirementID
                         INNER JOIN
                         RequirementMaster AS RM WITH (NOLOCK)
                         ON s.RequirementID = RM.RequirementID
                         INNER JOIN
                         #UserByLocation AS UL WITH (NOLOCK)
                         ON UL.UserID = UM.UserID
                         INNER JOIN
                         MultipleSelection AS MS1 WITH (NOLOCK)
                         ON MS1.SelectionID = S.SelectionID
                            AND MS1.ActionTaken = 3
                         INNER JOIN
                         UserMaster AS UM1 WITH (NOLOCK)
                         ON UM1.USERID = MS1.UserID
                WHERE    Ms.CompanyID = @CompanyID
                         AND MS.ActionTaken >= 5
                         AND (MS.ActionTaken NOT IN (8, 9, 10))
                         AND MS.ActionTakenDate BETWEEN @StartDate AND @EndDate
                GROUP BY UM1.UserId) AS CurrInt
               ON UL.UserId = CurrInt.UserId
               LEFT OUTER JOIN
               (SELECT   UM1.UserId,
                         COUNT(RM.RequirementID) AS 'TotalHired'
                FROM     dbo.Selection AS S WITH (NOLOCK)
                         INNER JOIN
                         dbo.SingleSelection AS SS WITH (NOLOCK)
                         ON SS.SelectionID = S.SelectionID
                         INNER JOIN
                         dbo.MultipleSelection AS MS WITH (NOLOCK)
                         ON S.SelectionID = MS.SelectionID
                         INNER JOIN
                         DBO.RequirementMaster AS RM WITH (NOLOCK)
                         ON S.RequirementID = RM.RequirementID
                         INNER JOIN
                         dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK)
                         ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                         INNER JOIN
                         dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK)
                         ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                         INNER JOIN
                         UserMaster AS UM WITH (NOLOCK)
                         ON um.UserID = Ms.UserID
                         INNER JOIN
                         EmploymentOfferAcceptedTXN AS EOATXN WITH (NOLOCK)
                         ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                         LEFT OUTER JOIN
                         EmploymentProjectStatusDetail AS EPSD WITH (NOLOCK)
                         ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                         LEFT OUTER JOIN
                         Employment AS E WITH (NOLOCK)
                         ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                         INNER JOIN
                         #ClientAccountRequirment AS CAR WITH (NOLOCK)
                         ON CAR.RequirementID = S.RequirementID
                         INNER JOIN
                         #UserByLocation AS UL WITH (NOLOCK)
                         ON UL.UserID = UM.UserID
                         INNER JOIN
                         MultipleSelection AS MS1 WITH (NOLOCK)
                         ON MS1.SelectionID = S.SelectionID
                            AND MS1.ActionTaken = 3
                         INNER JOIN
                         UserMaster AS UM1 WITH (NOLOCK)
                         ON UM1.USERID = MS1.UserID
                WHERE    SS.CompanyID = @CompanyID
                         AND SS.ActionID = 7
                         AND Ms.actionTaken = 7
                         AND OAM.HiringStatusID = 2
                         AND isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate) BETWEEN @StartDate AND @EndDate
                         AND RM.ClientID <> 110
                GROUP BY UM1.UserID) AS CurrHire
               ON UL.UserID = CurrHire.UserID;
        DECLARE @PYearStartDate AS DATETIME, @PYearEndDate AS DATETIME;
        IF @Type = 1
            BEGIN
                SET @PYearStartDate = DATEADD(DAY, -1, @StartDate);
                SET @PYearEndDate = DATEADD(DAY, -1, @EndDate);
            END
        ELSE
            IF @Type = 2
                BEGIN
                    SET @PYearStartDate = DATEADD(day, -7, DATEADD(wk, DATEDIFF(wk, 0, @StartDate), -1));
                    SET @PYearEndDate = DATEADD(WK, DATEDIFF(WK, 0, @StartDate), -2);
                END
            ELSE
                IF @Type = 3
                    BEGIN
                        SET @PYearStartDate = DATEADD(MONTH, DATEDIFF(MONTH, 0, @StartDate) - 1, 0);
                        SET @PYearEndDate = DATEADD(MONTH, DATEDIFF(MONTH, -1, @StartDate) - 1, -1);
                    END
                ELSE
                    IF @Type = 4
                        BEGIN
                            SET @PYearStartDate = DATEADD(QQ, DATEDIFF(QQ, 0, Dateadd(ms, -6, Dateadd(qq, Datediff(qq, 0, @StartDate), 0))), 0);
                            SET @PYearEndDate = Dateadd(ms, -6, Dateadd(qq, Datediff(qq, 0, @StartDate), -1));
                        END
                    ELSE
                        IF @Type = 5
                            BEGIN
                                SET @PYearStartDate = DATEADD(YY, DATEDIFF(YY, 0, DATEADD(year, -1, @StartDate)), 0);
                                SET @PYearEndDate = DATEADD(s, -1, DATEADD(YY, DATEDIFF(YY, 0, DATEADD(YY, DATEDIFF(YY, 0, DATEADD(year, -1, @StartDate)), 0)) + 1, -1));
                            END
                        ELSE
                            BEGIN
                                DECLARE @dayDiff AS INT = datediff(day, @enddate, @startdate);
                                SET @PYearEndDate = DATEADD(day, -1, @StartDate);
                                SET @PYearStartDate = DATEADD(day, @dayDiff, @PYearEndDate);
                            END
        SET @EndDate = @PYearEndDate;
        SET @StartDate = @PYearStartDate;
        SET @EndDate = DATEADD(ms, 86399997, @EndDate);
        TRUNCATE TABLE #UserList;
        INSERT INTO #UserList (UserId)
        SELECT UM.UserId
        FROM   RequirementMaster AS RM WITH (NOLOCK)
               INNER JOIN
               RequirementAssignTxn AS RAT WITH (NOLOCK)
               ON RAT.RequirementID = RM.RequirementID
               INNER JOIN
               UserMaster AS UM WITH (NOLOCK)
               ON UM.USERID = RAT.UserID
        WHERE  UM.RoleID IN (2, 8, 28, 35, 36, 13, 14)
               AND CAST (RAT.RequirementAssignDate AS DATE) BETWEEN CAST (@StartDate AS DATE) AND CAST (@EndDate AS DATE)
        UNION
        SELECT MS.UserID
        FROM   MultipleSelection AS MS WITH (NOLOCK)
               INNER JOIN
               dbo.SingleSelection AS SS WITH (NOLOCK)
               ON SS.SelectionID = MS.SelectionID
               INNER JOIN
               dbo.SubmissionTXN AS ST WITH (NOLOCK)
               ON ST.MultipleSelectionID = MS.MultipleSelectionID
               INNER JOIN
               dbo.SubmissionMaster AS SM WITH (NOLOCK)
               ON SM.SubmissionID = ST.SubmissionID
               INNER JOIN
               UserMaster AS UM WITH (NOLOCK)
               ON um.UserID = Ms.UserID
               INNER JOIN
               Selection AS S WITH (NOLOCK)
               ON S.SelectionID = MS.SelectionID
               INNER JOIN
               #ClientAccountRequirment AS CAR WITH (NOLOCK)
               ON CAR.RequirementID = S.RequirementID
               INNER JOIN
               #UserByLocation AS UL WITH (NOLOCK)
               ON UL.UserID = UM.UserID
               INNER JOIN
               RequirementMaster AS RM WITH (NOLOCK)
               ON s.RequirementID = RM.RequirementID
        WHERE  Ms.CompanyID = @CompanyID
               AND MS.ActionTaken = 3
               AND SM.SubmissionStatus = 2
               AND SS.ActionID >= 3
               AND MS.ActionTakenDate BETWEEN @StartDate AND @EndDate
        UNION
        SELECT UM1.UserId
        FROM   dbo.MultipleSelection AS MS WITH (NOLOCK)
               INNER JOIN
               dbo.Selection AS S WITH (NOLOCK)
               ON S.SelectionID = MS.SelectionID
               INNER JOIN
               dbo.SingleSelection AS SS WITH (NOLOCK)
               ON SS.SelectionID = S.SelectionID
               INNER JOIN
               dbo.InterviewTXN AS IT WITH (NOLOCK)
               ON IT.MultipleSelectionID = MS.MultipleSelectionID
               INNER JOIN
               dbo.InterviewMaster AS IM WITH (NOLOCK)
               ON IT.InterviewID = IM.InterviewID
               INNER JOIN
               UserMaster AS UM WITH (NOLOCK)
               ON um.UserID = Ms.UserID
               INNER JOIN
               #ClientAccountRequirment AS CAR WITH (NOLOCK)
               ON CAR.RequirementID = S.RequirementID
               INNER JOIN
               RequirementMaster AS RM WITH (NOLOCK)
               ON s.RequirementID = RM.RequirementID
               INNER JOIN
               #UserByLocation AS UL WITH (NOLOCK)
               ON UL.UserID = UM.UserID
               INNER JOIN
               MultipleSelection AS MS1 WITH (NOLOCK)
               ON MS1.SelectionID = S.SelectionID
                  AND MS1.ActionTaken = 3
               INNER JOIN
               UserMaster AS UM1 WITH (NOLOCK)
               ON UM1.USERID = MS1.UserID
        WHERE  Ms.CompanyID = @CompanyID
               AND MS.ActionTaken >= 5
               AND (MS.ActionTaken NOT IN (8, 9, 10))
               AND MS.ActionTakenDate BETWEEN @StartDate AND @EndDate
        UNION
        SELECT UM1.UserId
        FROM   dbo.Selection AS S WITH (NOLOCK)
               INNER JOIN
               dbo.SingleSelection AS SS WITH (NOLOCK)
               ON SS.SelectionID = S.SelectionID
               INNER JOIN
               dbo.MultipleSelection AS MS WITH (NOLOCK)
               ON S.SelectionID = MS.SelectionID
               INNER JOIN
               DBO.RequirementMaster AS RM WITH (NOLOCK)
               ON S.RequirementID = RM.RequirementID
               INNER JOIN
               dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK)
               ON OAT.MultipleSelectionID = MS.MultipleSelectionID
               INNER JOIN
               dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK)
               ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
               INNER JOIN
               UserMaster AS UM WITH (NOLOCK)
               ON um.UserID = Ms.UserID
               INNER JOIN
               EmploymentOfferAcceptedTXN AS EOATXN WITH (NOLOCK)
               ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
               LEFT OUTER JOIN
               EmploymentProjectStatusDetail AS EPSD WITH (NOLOCK)
               ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
               LEFT OUTER JOIN
               Employment AS E WITH (NOLOCK)
               ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
               INNER JOIN
               #ClientAccountRequirment AS CAR WITH (NOLOCK)
               ON CAR.RequirementID = S.RequirementID
               INNER JOIN
               #UserByLocation AS UL WITH (NOLOCK)
               ON UL.UserID = UM.UserID
               INNER JOIN
               MultipleSelection AS MS1 WITH (NOLOCK)
               ON MS1.SelectionID = S.SelectionID
                  AND MS1.ActionTaken = 3
               INNER JOIN
               UserMaster AS UM1 WITH (NOLOCK)
               ON UM1.USERID = MS1.UserID
        WHERE  SS.CompanyID = @CompanyID
               AND SS.ActionID = 7
               AND Ms.actionTaken = 7
               AND OAM.HiringStatusID = 2
               AND isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate) BETWEEN @StartDate AND @EndDate
               AND RM.ClientID <> 110;
        TRUNCATE TABLE #ClientAccountRequirment;
        INSERT INTO #ClientAccountRequirment
        SELECT rm.RequirementID
        FROM   RequirementMaster AS RM WITH (NOLOCK)
               INNER JOIN
               ClientMaster AS CLIENT WITH (NOLOCK)
               ON RM.ClientID = CLIENT.ClientID
			   INNER JOIN ClientAccountType AS ctype WITH (NOLOCK)
               ON ctype.ClientAccountTypeID = CLIENT.ClientAccountTypeID
        WHERE  ctype.CompanyID = @CompanyID;

        INSERT INTO #PrvClientSummary (UserID, TotalJobs, TotalSubmission, TotalInterview, TotalHired, StartDate, EndDate)
        SELECT UL.UserID,
               PrvReq.TotalJobs,
               PrvSub.TotalSubmission,
               PrvInt.TotalInterview,
               PrvHire.TotalHired,
               @startDate AS StartDate,
               @EndDate AS EndDate
        FROM   #UserList AS UL
               LEFT OUTER JOIN
               (SELECT   UM.UserId,
                         COUNT(RM.RequirementID) AS 'TotalJobs'
                FROM     RequirementMaster AS RM WITH (NOLOCK)
                         INNER JOIN
                         RequirementAssignTxn AS RAT WITH (NOLOCK)
                         ON RAT.RequirementID = RM.RequirementID
                         INNER JOIN
                         UserMaster AS UM WITH (NOLOCK)
                         ON UM.USERID = RAT.UserID
                WHERE    UM.RoleID IN (2, 8, 28, 35, 36, 13, 14)
                         AND CAST (RAT.RequirementAssignDate AS DATE) BETWEEN CAST (@StartDate AS DATE) AND CAST (@EndDate AS DATE)
                GROUP BY UM.UserId) AS PrvReq
               ON UL.UserID = PrvReq.UserID
               LEFT OUTER JOIN
               (SELECT   MS.UserID,
                         COUNT(RM.RequirementID) AS 'TotalSubmission'
                FROM     MultipleSelection AS MS WITH (NOLOCK)
                         INNER JOIN
                         dbo.SingleSelection AS SS WITH (NOLOCK)
                         ON SS.SelectionID = MS.SelectionID
                         INNER JOIN
                         dbo.SubmissionTXN AS ST WITH (NOLOCK)
                         ON ST.MultipleSelectionID = MS.MultipleSelectionID
                         INNER JOIN
                         dbo.SubmissionMaster AS SM WITH (NOLOCK)
                         ON SM.SubmissionID = ST.SubmissionID
                         INNER JOIN
                         UserMaster AS UM WITH (NOLOCK)
                         ON um.UserID = Ms.UserID
                         INNER JOIN
                         Selection AS S WITH (NOLOCK)
                         ON S.SelectionID = MS.SelectionID
                         INNER JOIN
                         #ClientAccountRequirment AS CAR WITH (NOLOCK)
                         ON CAR.RequirementID = S.RequirementID
                         INNER JOIN
                         #UserByLocation AS UL WITH (NOLOCK)
                         ON UL.UserID = UM.UserID
                         INNER JOIN
                         RequirementMaster AS RM WITH (NOLOCK)
                         ON s.RequirementID = RM.RequirementID
                WHERE    Ms.CompanyID = @CompanyID
                         AND MS.ActionTaken = 3
                         AND SM.SubmissionStatus = 2
                         AND SS.ActionID >= 3
                         AND MS.ActionTakenDate BETWEEN @StartDate AND @EndDate
                GROUP BY Ms.UserId) AS PrvSub
               ON UL.UserID = PrvSub.UserID
               LEFT OUTER JOIN
               (SELECT   UM1.UserID,
                         COUNT(RM.RequirementID) AS 'TotalInterview'
                FROM     dbo.MultipleSelection AS MS WITH (NOLOCK)
                         INNER JOIN
                         dbo.Selection AS S WITH (NOLOCK)
                         ON S.SelectionID = MS.SelectionID
                         INNER JOIN
                         dbo.SingleSelection AS SS WITH (NOLOCK)
                         ON SS.SelectionID = S.SelectionID
                         INNER JOIN
                         dbo.InterviewTXN AS IT WITH (NOLOCK)
                         ON IT.MultipleSelectionID = MS.MultipleSelectionID
                         INNER JOIN
                         dbo.InterviewMaster AS IM WITH (NOLOCK)
                         ON IT.InterviewID = IM.InterviewID
                         INNER JOIN
                         UserMaster AS UM WITH (NOLOCK)
                         ON um.UserID = Ms.UserID
                         INNER JOIN
                         #ClientAccountRequirment AS CAR WITH (NOLOCK)
                         ON CAR.RequirementID = S.RequirementID
                         INNER JOIN
                         RequirementMaster AS RM WITH (NOLOCK)
                         ON s.RequirementID = RM.RequirementID
                         INNER JOIN
                         #UserByLocation AS UL WITH (NOLOCK)
                         ON UL.UserID = UM.UserID
                         INNER JOIN
                         MultipleSelection AS MS1 WITH (NOLOCK)
                         ON MS1.SelectionID = S.SelectionID
                            AND MS1.ActionTaken = 3
                         INNER JOIN
                         UserMaster AS UM1 WITH (NOLOCK)
                         ON UM1.USERID = MS1.UserID
                WHERE    Ms.CompanyID = @CompanyID
                         AND MS.ActionTaken >= 5
                         AND (MS.ActionTaken NOT IN (8, 9, 10))
                         AND MS.ActionTakenDate BETWEEN @StartDate AND @EndDate
                GROUP BY UM1.UserID) AS PrvInt
               ON UL.UserID = PrvInt.UserID
               LEFT OUTER JOIN
               (SELECT   UM1.UserID,
                         COUNT(RM.RequirementID) AS 'TotalHired'
                FROM     dbo.Selection AS S WITH (NOLOCK)
                         INNER JOIN
                         dbo.SingleSelection AS SS WITH (NOLOCK)
                         ON SS.SelectionID = S.SelectionID
                         INNER JOIN
                         dbo.MultipleSelection AS MS WITH (NOLOCK)
                         ON S.SelectionID = MS.SelectionID
                         INNER JOIN
                         DBO.RequirementMaster AS RM WITH (NOLOCK)
                         ON S.RequirementID = RM.RequirementID
                         INNER JOIN
                         dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK)
                         ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                         INNER JOIN
                         dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK)
                         ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                         INNER JOIN
                         UserMaster AS UM WITH (NOLOCK)
                         ON um.UserID = Ms.UserID
                         INNER JOIN
                         EmploymentOfferAcceptedTXN AS EOATXN WITH (NOLOCK)
                         ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                         LEFT OUTER JOIN
                         EmploymentProjectStatusDetail AS EPSD WITH (NOLOCK)
                         ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                         LEFT OUTER JOIN
                         Employment AS E WITH (NOLOCK)
                         ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                         INNER JOIN
                         #ClientAccountRequirment AS CAR WITH (NOLOCK)
                         ON CAR.RequirementID = S.RequirementID
                         INNER JOIN
                         #UserByLocation AS UL WITH (NOLOCK)
                         ON UL.UserID = UM.UserID
                         INNER JOIN
                         MultipleSelection AS MS1 WITH (NOLOCK)
                         ON MS1.SelectionID = S.SelectionID
                            AND MS1.ActionTaken = 3
                         INNER JOIN
                         UserMaster AS UM1 WITH (NOLOCK)
                         ON UM1.USERID = MS1.UserID
                WHERE    SS.CompanyID = @CompanyID
                         AND SS.ActionID = 7
                         AND Ms.actionTaken = 7
                         AND OAM.HiringStatusID = 2
                         AND isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate) BETWEEN @StartDate AND @EndDate
                         AND RM.ClientID <> 110
                GROUP BY UM1.UserID) AS PrvHire
               ON UL.UserID = PrvHire.UserID;
        IF Object_id('tempdb..#UserList1') IS NOT NULL
            BEGIN
                DROP TABLE #UserList1;
            END
        CREATE TABLE #UserList1 (
            UserID INT
        );
        INSERT INTO #userList1
        SELECT C.userID
        FROM   #CurrClientSummary AS C
        UNION
        SELECT p.userID
        FROM   #PrvClientSummary AS P
        UNION
        SELECT 0 AS userID;
        WITH     UL
        AS       (SELECT T.UserID,
                         CM.DisplayUserName
                  FROM   #userList1 AS T
                         INNER JOIN
                         UserMaster AS CM WITH (NOLOCK)
                         ON T.UserID = CM.UserID
                  UNION
                  SELECT 0 AS UserID,
                         '-Over all:' AS DisplayUserName),
                 PrvClientSummary
        AS       (SELECT P.UserID,
                         CAST (P.TotalJobs AS DECIMAL (9, 2)) AS TotalJobs,
                         CAST (P.TotalSubmission AS DECIMAL (9, 2)) AS TotalSubmission,
                         CAST (P.TotalInterview AS DECIMAL (9, 2)) AS TotalInterview,
                         CAST (P.TotalHired AS DECIMAL (9, 2)) AS TotalHired
                  FROM   #PrvClientSummary AS P
                  UNION ALL
                  SELECT 0 AS UserID,
                         Sum(CAST (P.TotalJobs AS DECIMAL (9, 2))) AS TotalJobs,
                         SUM(CAST (P.TotalSubmission AS DECIMAL (9, 2))) AS TotalSubmission,
                         SUM(CAST (P.TotalInterview AS DECIMAL (9, 2))) AS TotalInterview,
                         SUM(CAST (P.TotalHired AS DECIMAL (9, 2))) AS TotalHired
                  FROM   #PrvClientSummary AS P),
                 CurrClientSummary
        AS       (SELECT C.UserID,
                         CAST (C.TotalJobs AS DECIMAL (9, 2)) AS TotalJobs,
                         CAST (C.TotalSubmission AS DECIMAL (9, 2)) AS TotalSubmission,
                         CAST (C.TotalInterview AS DECIMAL (9, 2)) AS TotalInterview,
                         CAST (C.TotalHired AS DECIMAL (9, 2)) AS TotalHired
                  FROM   #CurrClientSummary AS C
                  UNION ALL
                  SELECT 0 AS UserID,
                         Sum(CAST (C.TotalJobs AS DECIMAL (9, 2))) AS TotalJobs,
                         SUM(CAST (C.TotalSubmission AS DECIMAL (9, 2))) AS TotalSubmission,
                         SUM(CAST (C.TotalInterview AS DECIMAL (9, 2))) AS TotalInterview,
                         SUM(CAST (C.TotalHired AS DECIMAL (9, 2))) AS TotalHired
                  FROM   #CurrClientSummary AS C),
                 RImp
        AS       (SELECT UL.UserID,
                         UL.DisplayUserName,
                         CAST (P.TotalJobs AS INT) AS PrvTotalJobs,
                         CAST (P.TotalSubmission AS INT) AS PrvTotalSubmission,
                         CAST (P.TotalInterview AS INT) AS PrvTotalInterview,
                         CAST (P.TotalHired AS INT) AS PrvTotalHired,
                         CAST (C.TotalJobs AS INT) AS TotalJobs,
                         CAST (C.TotalSubmission AS INT) AS TotalSubmission,
                         CAST (C.TotalInterview AS INT) AS TotalInterview,
                         CAST (C.TotalHired AS INT) AS TotalHired,
                         CAST (CASE WHEN P.TotalSubmission > 0 THEN (P.TotalSubmission / P.TotalJobs) ELSE 0 END AS DECIMAL (9, 2)) AS [SubPerJobsPrv],
                         CAST (CASE WHEN P.TotalSubmission > 0
                                         AND P.TotalHired > 0 THEN (P.TotalSubmission / P.TotalHired) ELSE 0 END AS DECIMAL (9, 2)) AS [SubToHirePrv],
                         CAST (CASE WHEN P.TotalSubmission > 0
                                         AND P.TotalInterview > 0 THEN (P.TotalSubmission / P.TotalInterview) ELSE 0 END AS DECIMAL (9, 2)) AS [SubToInterviewPrv],
                         CAST (CASE WHEN P.TotalHired > 0
                                         AND P.TotalInterview > 0 THEN (P.TotalInterview / P.TotalHired) ELSE 0 END AS DECIMAL (9, 2)) AS [InterviewToHirePrv],
                         CAST (CASE WHEN P.TotalHired > 0
                                         AND P.TotalJobs > 0 THEN (P.TotalHired / P.TotalJobs) ELSE 0 END AS DECIMAL (9, 2)) * 100 AS [CloseRatePrv],
                         CAST (CASE WHEN C.TotalSubmission > 0 THEN (C.TotalSubmission / C.TotalJobs) ELSE 0 END AS DECIMAL (9, 2)) AS [SubPerJobsCurr],
                         CAST (CASE WHEN C.TotalSubmission > 0
                                         AND C.TotalHired > 0 THEN (C.TotalSubmission / C.TotalHired) ELSE 0 END AS DECIMAL (9, 2)) AS [SubToHireCurr],
                         CAST (CASE WHEN C.TotalSubmission > 0
                                         AND C.TotalInterview > 0 THEN (C.TotalSubmission / C.TotalInterview) ELSE 0 END AS DECIMAL (9, 2)) AS [SubToInterviewCurr],
                         CAST (CASE WHEN C.TotalHired > 0
                                         AND C.TotalInterview > 0 THEN (C.TotalInterview / C.TotalHired) ELSE 0 END AS DECIMAL (9, 2)) AS [InterviewToHireCurr],
                         CAST (CASE WHEN C.TotalHired > 0
                                         AND C.TotalJobs > 0 THEN (C.TotalHired / C.TotalJobs) ELSE 0 END AS DECIMAL (9, 2)) * 100 AS [CloseRateCurr]
                  FROM   UL
                         LEFT OUTER JOIN
                         PrvClientSummary AS P
                         ON P.UserID = UL.UserID
                         LEFT OUTER JOIN
                         CurrClientSummary AS C
                         ON C.UserID = UL.UserID)
        SELECT   UM.UserID,
                 CASE WHEN t.DisplayUserName = '-Over all:' THEN 'Over All' ELSE UM.DisplayUserName END AS UserName,
                 UMparent.DisplayUserName AS ReportTo,
                 PrvTotalJobs,
                 PrvTotalSubmission,
                 PrvTotalInterview,
                 PrvTotalHired,
                 TotalJobs,
                 TotalSubmission,
                 TotalInterview,
                 TotalHired,
                 SubPerJobsPrv,
                 SubToHirePrv,
                 SubToInterviewPrv,
                 InterviewToHirePrv,
                 CloseRatePrv,
                 SubPerJobsCurr,
                 SubToHireCurr,
                 SubToInterviewCurr,
                 InterviewToHireCurr,
                 CloseRateCurr,
                 CAST (CASE WHEN [SubPerJobsPrv] <> 0 THEN ([SubPerJobsCurr] / [SubPerJobsPrv]) - 1 ELSE 0 END AS DECIMAL (9, 2)) AS [SubPerJobsRI],
                 CAST (CASE WHEN [SubToHirecurr] <> 0 THEN ([SubToHirePrv] / [SubToHireCurr]) - 1 ELSE 0 END AS DECIMAL (9, 2)) AS [SubToHireRI],
                 CAST (CASE WHEN [SubToInterviewCurr] <> 0 THEN ([SubToInterviewPrv] / [SubToInterviewCurr]) - 1 ELSE 0 END AS DECIMAL (9, 2)) AS [SubToInterviewRI],
                 CAST (CASE WHEN [InterviewToHireCurr] <> 0 THEN ([InterviewToHirePrv] / [InterviewToHireCurr]) - 1 ELSE 0 END AS DECIMAL (9, 2)) AS [InterviewToHireRI],
                 CAST (CASE WHEN [CloseRatePrv] <> 0 THEN ([CloseRateCurr] / [CloseRatePrv]) - 1 ELSE 0 END AS DECIMAL (9, 2)) AS [CloseRateRI]
        FROM     UserMaster AS UM WITH (NOLOCK)
                 LEFT OUTER JOIN
                 RImp AS T
                 ON T.UserID = UM.UserID
                 LEFT OUTER JOIN
                 UserReportAuthority AS RAU WITH (NOLOCK)
                 ON RAU.UserID = T.UserID
                 LEFT OUTER JOIN
                 UserMaster AS UMparent WITH (NOLOCK)
                 ON UMparent.UserID = rau.ParentUserID
				 INNER JOIN (
					 SELECT   userid, uct.companyid
					 FROM     usercompanytxn uct WITH (nolock)
					 WHERE    companyid = @CompanyID
					 GROUP BY userid, companyid ) uct  ON uct.userid = um.userid
				WHERE    UM.Isactive = 1
                 AND UM.RoleID IN (8, 35, 36, 13, 14)
                 AND ((@UserID IS NULL
                       AND 1 = 1)
                      OR (@UserID IS NOT NULL
                          AND UM.UserID = @UserID))
        ORDER BY t.DisplayUserName ASC;
        DROP TABLE #PrvClientSummary;
        DROP TABLE #CurrClientSummary;
        DROP TABLE #UserList1;
        DROP TABLE #UserByLocation;
        DROP TABLE #ClientAccountRequirment;
        SET NOCOUNT OFF;
    END TRY
    BEGIN CATCH
        EXECUTE uspErrorHandling ;
    END CATCH
END

GO

