CREATE PROCEDURE [Beta_usp_RangamJobsAsXML] 
	-- =============================================
	-- Author:		Haresh Kyada
	-- Create date: 10 AUG 2020
	-- Description:	Open jobs for Portal CLIENT
	--				EXEC Beta_usp_RangamJobsAsXML
	-- =============================================
@PortalID INT = 19 -- default is rangam caree page  portal
AS
BEGIN
	BEGIN TRY		
		SET NOCOUNT ON;

		IF(@PortalID=0)
			BEGIN
				SET @PortalID=19
			END


		DECLARE @siteUrl VARCHAR(250) = 'https://www.rangam.com/Jobs/jobdetails/';
		DECLARE @PreStr Varchar(20) =''

		SELECT 2 AS Tag,
                    1 AS Parent,
                    RM.RequirementID
					,CONCAT(Left(RM.Requirementcode,Charindex('-',RM.Requirementcode)), SUBSTRING(Right(Requirementcode,LEN(Requirementcode)-LEN(Left(Requirementcode,Charindex('-',Requirementcode)))), charindex('-',Right(Requirementcode,LEN(Requirementcode)-LEN(Left(Requirementcode,Charindex('-',Requirementcode)))))+1, LEN(Requirementcode))) AS RequirementCode
                    ,'<a href="'+@SiteURL+CAST(RM.RequirementID AS VARCHAR(30))+'">'+CONCAT(LEFT(Requirementcode, CHARINDEX('-', Requirementcode)), SUBSTRING(RIGHT(Requirementcode, LEN(Requirementcode)-LEN(LEFT(Requirementcode, CHARINDEX('-', Requirementcode)))), CHARINDEX('-', RIGHT(Requirementcode, LEN(Requirementcode)-LEN(LEFT(Requirementcode, CHARINDEX('-', Requirementcode)))))+1, LEN(Requirementcode)))+'</a>' AS SiteURL,
                    JTM.JobTitleText,
                    RequirementJobDescription,
                    rad.RegionName,
                    rad.CountryShortName
					,rad.CityName
					,rad.StateName
					,rad.ZIPCode
                    ,'Rangam Consultants Inc.' AS CompanyName,
                    RM.CreatedDate AS CreatedDate                    
					,CM.CategoryName
                    ,ISNULL(UM.UserEmail, '--') AS UserEmail,
                    '908-704-8843' + ' X ' + ISNULL(UM.Extension,'') AS Phone,
					rad.Address1,
                    JType.JobTypeText                   
                    ,CASE WHEN PTM.PayRateTypeID=5 THEN 'Annually' ELSE  ptm.PayRateTypeText END as compensation_interval
					,rpt.PayRateToCandidate as compensation_min
					,rpt.PayRateToCandidate as compensation_max
					,'USD' as compensation_currency
					,'<a href="'+ @SiteURL + CAST(RM.RequirementID AS Varchar(30)) +  '?pid='+LTRIM(RTRIM(STR(@PortalID))) + '">' + CONCAT(Left(Requirementcode,Charindex('-',Requirementcode)), SUBSTRING(Right(Requirementcode,LEN(Requirementcode)-LEN(Left(Requirementcode,Charindex('-',Requirementcode)))), charindex('-',Right(Requirementcode,LEN(Requirementcode)-LEN(Left(Requirementcode,Charindex('-',Requirementcode)))))+1, LEN(Requirementcode))) + '</a>' AS [job!1!url!CDATA]
					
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
				  LEFT JOIN CategoryMaster CM WITH(NOLOCK) ON CM.CategoryID=RM.CategoryID
				  LEFT JOIN RequirementRate RPT	WITH(NOLOCK) ON RPT.RequirementID=RM.RequirementID
				  LEFT JOIN PayRateTypeMaster PTM WITH(NOLOCK) ON PTM.PayRateTypeID=RPT.PayRateTypeID

             WHERE RM.CompanyID = 1
                   AND (((StatusID = 6
                          AND ISNULL(RD.ModifiedDate, rm.CreatedDate) > DATEADD(D, -15, GETDATE()))
                         OR (StatusID = 10
                             AND ISNULL(RD.ModifiedDate, rm.CreatedDate) > DATEADD(D, -10, GETDATE())))
                        OR (StatusID IN(1, 11)
                   AND 1 = 1))
             ORDER BY RM.RequirementID DESC;

			 SELECT  1 as Tag
				,NULL as Parent
				,null as [source!1!ELEMENT]
				,GETDATE() as [source!1!lastBuildDate!ELEMENT]
				--,'http://dev.ziprecruiter.com:4014' as [source!1!publisherurl!ELEMENT]
				--,'ZipRecruiter' as [source!1!publisher!ELEMENT]
				,NULL as [job!2!referencenumber!ELEMENT]
				,NULL as [job!2!title!ELEMENT]
				,NULL as [job!2!description!CDATA]
				,NULL as [job!2!country!ELEMENT]
				,NULL as [job!2!city!ELEMENT]
				,NULL as [job!2!state!ELEMENT]
				,NULL as [job!2!postalcode!ELEMENT]
				,NULL as [job!2!company!ELEMENT]
				,NULL as [job!2!date!ELEMENT]
				,NULL as [job!2!category!CDATA]				
				,NULL AS [job!2!email!CDATA]
				,NULL AS [job!2!phone!CDATA]
				,NULL as [job!2!address!ELEMENT]
				,NULL as [job!2!jobtype!ELEMENT]
				,NULL as [job!2!experience!ELEMENT]
				,NULL as [job!2!education!ELEMENT]
				,NULL as [job!2!compensation_interval!ELEMENT]
				,NULL as [job!2!compensation_min!ELEMENT]
				,NULL as [job!2!compensation_max!ELEMENT]
				,NULL as [job!2!compensation_currency!ELEMENT]
				,NULL as [job!2!url!CDATA]
		UNION ALL

		SELECT 2 as Tag
						,1 as Parent
						,RequirementID as [source!2!RequirementID!ELEMENT]
						,GETDATE()as [source!1!lastBuildDate!ELEMENT]
						--,'http://dev.ziprecruiter.com:4014 'as [source!1!publisherurl!ELEMENT]
						--,'ZipRecruiter' as [source!1!publisher!ELEMENT]
						,CONCAT(Left(Requirementcode,Charindex('-',Requirementcode)), SUBSTRING(Right(Requirementcode,LEN(Requirementcode)-LEN(Left(Requirementcode,Charindex('-',Requirementcode)))), charindex('-',Right(Requirementcode,LEN(Requirementcode)-LEN(Left(Requirementcode,Charindex('-',Requirementcode)))))+1, LEN(Requirementcode))) AS RequirementCode
						,JobTitleText as title
						,RequirementJobDescription as [job!1!description!CDATA]
						,CountryShortName as country
						,CityName as city
						,StateName as state
						,ZIPCode as postalcode
						,'Rangam Consultants Inc.' as company
						,CreatedDate as date
						,CategoryName as [job!1!category!CDATA]
						,ISNULL(UserEmail,'--') as [job!1!email!CDATA]
						,Phone AS [job!1!phone!CDATA]
						,Address1 as address
						,JobTypeText as jobtype
						,'' as experience
						,'' as education
						,compensation_interval
						,compensation_min
						,compensation_max
						,'USD' as compensation_currency
						,'<a href="'+ @SiteURL + CAST(RequirementID AS Varchar(30)) +  '?pid='+LTRIM(RTRIM(STR(@PortalID))) + '">' + CONCAT(Left(Requirementcode,Charindex('-',Requirementcode)), SUBSTRING(Right(Requirementcode,LEN(Requirementcode)-LEN(Left(Requirementcode,Charindex('-',Requirementcode)))), charindex('-',Right(Requirementcode,LEN(Requirementcode)-LEN(Left(Requirementcode,Charindex('-',Requirementcode)))))+1, LEN(Requirementcode))) + '</a>' AS [job!1!url!CDATA]
					FROM #BasicDetailRequirement
					FOR XML EXPLICIT;
					DROP TABLE #BasicDetailRequirement;

		SET NOCOUNT OFF;
	END TRY       
		BEGIN CATCH
			EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

