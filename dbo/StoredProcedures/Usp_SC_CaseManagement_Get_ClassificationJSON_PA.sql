/******************************************************************************************
 Name :  dbo.Usp_SC_CaseManagement_Get_ClassificationJSON_PA
 Desc :  • StandardFields            → Status / Priority / (optional) Stages
         • ClassificationData        → RequestTypes (under “Request from email” only)
         • ***Options now include both ID & Text for list-type controls***
 Parms:  @ClientID   INT = NULL
         @CategoryID INT = NULL      -- CaseManagementTicketCategoryMasterID
******************************************************************************************/
CREATE PROCEDURE [dbo].[Usp_SC_CaseManagement_Get_ClassificationJSON_PA]
          @ClientID   INT = NULL,
          @CategoryID INT = NULL
AS
SET NOCOUNT ON;

/*════════ 1 ▍STANDARD LISTS ═══════════════════════════════════════*/
DECLARE @JsonStatus   NVARCHAR(MAX) ,
        @JsonPriority NVARCHAR(MAX) ,
        @JsonStages   NVARCHAR(MAX);

SELECT @JsonStatus =
       '[' + STRING_AGG(QUOTENAME(ML.Value,'"'),',')
             WITHIN GROUP (ORDER BY ML.SortOrder,ML.Value) + ']'
FROM   dbo.CaseManagementMasterList ML
WHERE  ML.IsActive=1 AND ML.Name=N'Status'
  AND (@CategoryID IS NULL OR ML.CaseManagementTicketCategoryMasterID=@CategoryID);

SELECT @JsonPriority =
       '[' + STRING_AGG(QUOTENAME(ML.Value,'"'),',')
             WITHIN GROUP (ORDER BY ML.SortOrder,ML.Value) + ']'
FROM   dbo.CaseManagementMasterList ML
WHERE  ML.IsActive=1 AND ML.Name=N'Priority'
  AND (@CategoryID IS NULL OR ML.CaseManagementTicketCategoryMasterID=@CategoryID);

SELECT @JsonStages =
       '[' + STRING_AGG(QUOTENAME(ML.Value,'"'),',')
             WITHIN GROUP (ORDER BY ML.SortOrder,ML.Value) + ']'
FROM   dbo.CaseManagementMasterList ML
WHERE  ML.IsActive=1 AND ML.Name=N'Stages'
  AND (@CategoryID IS NULL OR ML.CaseManagementTicketCategoryMasterID=@CategoryID);

/*════════ 2 ▍REQUEST-TYPE CATALOGUE (only “Request from email”) ═══*/
;WITH ReqTypes AS (        /* active RequestTypes under the single Entity */
        SELECT RT.RequestTypeID,
               RT.Name AS RequestTypeName
        FROM   dbo.CaseManagementRequestType RT  WITH (NOLOCK)
        JOIN   dbo.CaseManagementMasterList  E   WITH (NOLOCK)
               ON  E.MasterListID = RT.EntityID
        WHERE  RT.IsActive = 1
          AND  E.Name  = N'Entity'
          AND  E.Value = N'Request from email'
          AND (@CategoryID IS NULL
               OR E.CaseManagementTicketCategoryMasterID=@CategoryID)
          AND (@ClientID   IS NULL OR RT.ClientID = @ClientID)
)
/*──── Titles ───*/
,Titles AS (
        SELECT  RTT.RequestTypeTitleID,
                RTT.RequestTypeID,
                RTT.Name       AS TitleName,
                RTT.SortOrder
        FROM    dbo.CaseManagementRequestTypeTitle RTT WITH (NOLOCK)
        JOIN    ReqTypes R ON R.RequestTypeID = RTT.RequestTypeID
        WHERE   RTT.IsActive = 1
)
/*──── Controls ───*/
,Controls AS (
        SELECT  RTC.RequestTypeControlID,
                RTC.RequestTypeTitleID,
                RTC.Label        AS ControlLabel,
                RTC.IsRequired,
                RTC.Type,
                RTC.DataKey,
                RTC.SortOrder
        FROM    dbo.CaseManagementRequestTypeControl RTC WITH (NOLOCK)
        JOIN    Titles T ON T.RequestTypeTitleID = RTC.RequestTypeTitleID
        WHERE   RTC.IsActive = 1
)
/* ─── 1 ▍option list per control – plain NVARCHAR ─── */
,ControlOptions AS (
    SELECT  C.RequestTypeControlID ,
            ( SELECT ML.MasterListID AS ID,
                     ML.Value        AS Text
              FROM   dbo.CaseManagementMasterList ML WITH (NOLOCK)
              WHERE  ML.Name      = C.DataKey
                AND  ML.IsActive  = 1
                AND (@CategoryID IS NULL
                     OR ML.CaseManagementTicketCategoryMasterID = @CategoryID)
              ORDER BY ML.SortOrder , ML.MasterListID
              FOR JSON PATH
            ) AS OptionsJSON          -- ← **raw string here**
    FROM   Controls C
    WHERE  C.DataKey IS NOT NULL      -- list-type controls only
    GROUP  BY C.RequestTypeControlID , C.DataKey
)

/* ─── 2 ▍Controls array for each Title ─── */
,ControlsJSON AS (
    SELECT  T.RequestTypeTitleID ,
            (
              SELECT  C.RequestTypeControlID AS ControlID ,
                      C.ControlLabel ,
                      C.IsRequired ,
                      C.Type ,

                      /* =============== KEY POINT ============== */
                      CASE
                          WHEN O.OptionsJSON IS NULL
                          THEN NULL
                          ELSE JSON_QUERY(O.OptionsJSON)   -- ← unwrap here
                      END AS Options
                      /* ======================================== */

              FROM   Controls C
              LEFT   JOIN ControlOptions O
                     ON O.RequestTypeControlID = C.RequestTypeControlID
              WHERE  C.RequestTypeTitleID = T.RequestTypeTitleID
              ORDER  BY C.SortOrder , C.RequestTypeControlID
              FOR JSON PATH
            ) AS ControlsArr
    FROM   Titles T
)

/*──── Titles → JSON array per RequestType ───*/
,TitlesJSON AS (
        SELECT  R.RequestTypeID,
                ( SELECT  T.RequestTypeTitleID AS TitleID,
                          T.TitleName,
                          JSON_QUERY(CJ.ControlsArr) AS Controls
                  FROM    Titles T
                  JOIN    ControlsJSON CJ
                        ON CJ.RequestTypeTitleID = T.RequestTypeTitleID
                  WHERE   T.RequestTypeID = R.RequestTypeID
                  ORDER  BY T.SortOrder, T.RequestTypeTitleID
                  FOR JSON PATH
                ) AS TitleArr
        FROM   ReqTypes R
)
/*──── Final RequestType rows ───*/
,RequestTypesJSON AS (
        SELECT  R.RequestTypeName  AS RequestType,
                JSON_QUERY(TJ.TitleArr) AS Titles
        FROM    ReqTypes   R
        JOIN    TitlesJSON TJ ON TJ.RequestTypeID = R.RequestTypeID
)

/*════════ 3 ▍FINAL ONE-ROW RESULT ═════════════════════════════════*/
SELECT
    /* ---------- StandardFields ----------*/
    JSON_QUERY( (
        SELECT  JSON_QUERY(@JsonStatus)   AS Status,
                JSON_QUERY(@JsonPriority) AS Priority,
                CASE WHEN @JsonStages IS NULL
                     THEN NULL
                     ELSE JSON_QUERY(@JsonStages) END AS Stages
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
    ) )                                   AS StandardFields,

    /* ---------- ClassificationData ------*/
    JSON_QUERY( (
        SELECT  ( SELECT *
                  FROM   RequestTypesJSON
                  ORDER  BY RequestType
                  FOR JSON PATH
                ) AS RequestTypes
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
    ) )                                   AS ClassificationData
FOR JSON PATH, WITHOUT_ARRAY_WRAPPER;

GO

