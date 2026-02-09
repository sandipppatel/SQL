
CREATE FUNCTION [dbo].[UDF_Get_HoursBy_ProjectAndUser]
-- =============================================
-- Author: Sandip Patel
-- Create date	: 05/21/2018
-- Description	: User define function - Get_HoursBy_ProjectAndUser
-- Parameters	: Exec [Udf_Get_HoursBy_ProjectAndUser] '04/01/2018', '04/30/2018', 1
-- Used for SP India to fecth hours
-- =============================================
(
@StartDate DATETIME = NULL,
@EndDate   DATETIME = NULL,
@CompanyID TINYINT = 1,
@ClientName    VARCHAR(150) = '', 
@SubClientName VARCHAR(150) = ''
)
RETURNS VARCHAR(25)    
AS
     BEGIN
	IF @ClientName IS NULL
             BEGIN
                 SET @ClientName = '';
             END;
         IF @SubClientName IS NULL
            OR @SubClientName = ''
             BEGIN
                 SET @SubClientName = '-NA-';
             END;
             /*Get Data by User and Project Group by*/
		      DECLARE @GetWorkHoursOfClient TABLE
				 (ProjectTitle  VARCHAR(255),
				  TotalHrs      VARCHAR(25),
				  ProjectID     INT,
				  ClientName    VARCHAR(255),
				  SubClientName VARCHAR(255),
				  UserTotalCount INT
				 );
				  INSERT INTO @GetWorkHoursOfClient
				 (ProjectTitle,
				  TotalHrs,
				  ProjectID,
				  ClientName,
				  SubClientName,
				  UserTotalCount
				 )
             SELECT ProjectTitle,
				TotalHours = [dbo].[GetTimeFromMinutes](SUM(CAST([dbo].[udf_DurationToMinutes](REPLACE(TotalHours,':','.')) as INT))),
                    ProjectID,
                    [ClientName],
                    [SubClientName],
				Count(1)
             FROM  IntranetSPUserTimeSheet
             WHERE CAST(StartDate AS DATE)  = CAST(@StartDate AS DATE) 
			  AND CAST(EndDate AS DATE)  = CAST(@EndDate AS DATE)
             GROUP BY 
                      ProjectTitle,
                      ProjectID,
				  [ClientName],
                      [SubClientName]
             ORDER BY 
                      ProjectTitle,
                      ProjectID,
                      [ClientName],
                      [SubClientName];

  

	     DECLARE @CLIENTTOTALHrs VARCHAR(25)= '0:00', @UserCount int  = 0;
         IF EXISTS
         (
             SELECT 1
             FROM @GetWorkHoursOfClient
         )
	     BEGIN
                 IF @ClientName != ''
                    AND @SubClientName = '-NA-'
                     BEGIN
                             SELECT  @CLIENTTOTALHrs = 
								    [dbo].[GetTimeFromMinutes](SUM(CAST([dbo].[udf_DurationToMinutes](REPLACE(TotalHrs,':','.')) as INT)))
								    ,@UserCount = MAX(UserTotalCount)
                             FROM @GetWorkHoursOfClient T  
                             WHERE LTRIM(RTRIM(T.ClientName)) = LTRIM(RTRIM(@ClientName))
                             GROUP BY T.ClientName;
                     END;
                 ELSE
                 IF @ClientName != ''
                    AND @SubClientName != '-NA-'
                     BEGIN
                          
                             SELECT @CLIENTTOTALHrs =
								    [dbo].[GetTimeFromMinutes](SUM(CAST([dbo].[udf_DurationToMinutes](REPLACE(TotalHrs,':','.')) as INT)))
								    ,@UserCount = MAX(UserTotalCount)
                             FROM @GetWorkHoursOfClient T 
                             WHERE LTRIM(RTRIM(T.ClientName)) = LTRIM(RTRIM(@ClientName))
                                   AND LTRIM(RTRIM(T.SubClientName)) = LTRIM(RTRIM(@SubClientName))
                             GROUP BY T.ClientName,
                                      T.SubClientName;
                     END;
             END;

         RETURN CONCAT(ISNULL(@CLIENTTOTALHrs,'00:00'),'/',LTRIM(STR(@UserCount)));

     END;

GO

