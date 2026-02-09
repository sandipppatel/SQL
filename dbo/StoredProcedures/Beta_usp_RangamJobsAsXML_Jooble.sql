CREATE PROCEDURE [Beta_usp_RangamJobsAsXML_Jooble] 
	
-- =============================================
-- Author:		Shailesh Desai
-- Create date: 17 OCT 2019
-- Description:	Open jobs for Portal CLIENT
--				EXEC Beta_usp_RangamJobsAsXML_Jooble
-- =============================================
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @siteUrl VARCHAR(250)= 'https://www.rangam.com/Jobs/jobdetails/';
             DECLARE @PreStr VARCHAR(20)= '';
    

             SELECT 2 AS Tag,
                    1 AS Parent,
                    RM.RequirementID,
                    '<a href="'+@SiteURL+CAST(RM.RequirementID AS VARCHAR(30))+'">'+CONCAT(LEFT(Requirementcode, CHARINDEX('-', Requirementcode)), SUBSTRING(RIGHT(Requirementcode, LEN(Requirementcode)-LEN(LEFT(Requirementcode, CHARINDEX('-', Requirementcode)))), CHARINDEX('-', RIGHT(Requirementcode, LEN(Requirementcode)-LEN(LEFT(Requirementcode, CHARINDEX('-', Requirementcode)))))+1, LEN(Requirementcode)))+'</a>' AS SiteURL,
                    JTM.JobTitleText,
                    RequirementJobDescription,
                    rad.RegionName,
                    rad.CountryShortName,
                    'Rangam Consultants Inc.' AS CompanyName,
                    CONVERT(VARCHAR(10), rm.CreatedDate, 103) AS CreatedDate,
                    CONVERT(VARCHAR(10), rm.ModifiedDate, 103) AS ModifiedDate,
                    ISNULL(UM.UserEmail, '--') AS UserEmail,
                    '908-704-8843' + ' X ' + ISNULL(UM.Extension,'') AS Phone,
                    JType.JobTypeText,
                    '-' AS Salary,
                    '<a href="'+@SiteURL+CAST(RM.RequirementID AS VARCHAR(30))+'?pid=23'+'">'+CONCAT(LEFT(Requirementcode, CHARINDEX('-', Requirementcode)), SUBSTRING(RIGHT(Requirementcode, LEN(Requirementcode)-LEN(LEFT(Requirementcode, CHARINDEX('-', Requirementcode)))), CHARINDEX('-', RIGHT(Requirementcode, LEN(Requirementcode)-LEN(LEFT(Requirementcode, CHARINDEX('-', Requirementcode)))))+1, LEN(Requirementcode)))+'</a>' AS ApplyURL,
                    CONVERT(     VARCHAR(10), RM.RequirementCloseTentativeDate, 103) AS CloseTentativeDate
             INTO #BasicDetailRequirement
             FROM RequirementMaster RM WITH (NOLOCK)
                  INNER JOIN ClientMaster client WITH (NOLOCK) ON client.ClientID = RM.ClientID
                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
                  LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID
                  LEFT JOIN Beta_vw_AddressDetail RAD WITH (NOLOCK) ON RAD.AddressID = RL.AddressID
                  INNER JOIN JobTypeMaster JType WITH (NOLOCK) ON JType.JobTypeID = RM.JobTypeID
                  LEFT JOIN RequirementUserTxn RUTXN WITH (NOLOCK) ON RUTXN.RequirementID = RM.RequirementID
                  LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RUTXN.TeamLead
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
                  INNER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
             WHERE RM.CompanyID = 1
                   AND (((StatusID = 6
                          AND ISNULL(RD.ModifiedDate, rm.CreatedDate) > DATEADD(D, -15, GETDATE()))
                         OR (StatusID = 10
                             AND ISNULL(RD.ModifiedDate, rm.CreatedDate) > DATEADD(D, -10, GETDATE())))
                        OR (StatusID IN(1, 11)
                   AND 1 = 1))
             ORDER BY RM.RequirementID DESC;
             SELECT 1 AS Tag,
                    NULL AS Parent,
                    NULL AS [jobs!1!ELEMENT],
                    NULL AS [job!2!URL!CDATA],
                    NULL AS [job!2!name!CDATA],
                    NULL AS [job!2!description!CDATA],
                    NULL AS [job!2!region!CDATA],
    NULL AS [job!2!country!CDATA],
                    NULL AS [job!2!company!CDATA],
                    NULL AS [job!2!pubdate!CDATA],
                    NULL AS [job!2!updated!CDATA],
                    NULL AS [job!2!email!CDATA],
                    NULL AS [job!2!phone!CDATA],
                    NULL AS [job!2!jobtype!CDATA],
                    NULL AS [job!2!salary!ELEMENT],
                    NULL AS [job!2!apply_url!CDATA],
                    NULL AS [job!2!expire!CDATA]
             UNION ALL
             SELECT Tag,
                    Parent,
                    RequirementID AS [jobs!2!RequirementID!ELEMENT],
                    SiteURL AS [job!1!URL!CDATA],
                    JobTitleText AS [job!1!name!CDATA],
                    RequirementJobDescription AS [job!1!description!CDATA],
                    RegionName AS [job!1!region!CDATA],
                    CountryShortName AS [job!1!country!CDATA],
                    CompanyName AS [job!1!company!CDATA],
                    CreatedDate AS [job!1!pubdate!CDATA],
                    ModifiedDate AS [job!1!updated!CDATA],
                    UserEmail AS [job!1!email!CDATA],
                    Phone AS [job!1!phone!CDATA],
                    JobTypeText AS [job!1!jobtype!CDATA],
                    Salary AS [job!1!salary!ELEMENT],
                    ApplyURL AS [job!1!apply_url!CDATA],
                    CloseTentativeDate AS [job!1!expire!CDATA]
             FROM #BasicDetailRequirement
             FOR XML EXPLICIT;
             DROP TABLE #BasicDetailRequirement;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

