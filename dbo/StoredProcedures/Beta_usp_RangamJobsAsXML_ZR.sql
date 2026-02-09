CREATE PROCEDURE [Beta_usp_RangamJobsAsXML_ZR] 
	
	-- =============================================
	-- Author:		Shailesh Desai
	-- Create date: 21 OCT 2019
	-- Description:	Open jobs for Portal CLIENT
	--				EXEC Beta_usp_RangamJobsAsXML_ZR
	-- =============================================
AS
BEGIN
	BEGIN TRY		
		SET NOCOUNT ON;

		DECLARE @siteUrl VARCHAR(250) = 'https://www.rangam.com/Jobs/jobdetails/';
		DECLARE @PreStr Varchar(20) =''

		SELECT  1 as Tag
				,NULL as Parent
				,null as [source!1!ELEMENT]
				,GETDATE() as [source!1!lastBuildDate!ELEMENT]
				,'http://dev.ziprecruiter.com:4014 ' as [source!1!publisherurl!ELEMENT]
				,'ZipRecruiter' as [source!1!publisher!ELEMENT]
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
						,RM.RequirementID as [source!2!RequirementID!ELEMENT]
						,GETDATE()as [source!1!lastBuildDate!ELEMENT]
						,'http://dev.ziprecruiter.com:4014 'as [source!1!publisherurl!ELEMENT]
						,'ZipRecruiter' as [source!1!publisher!ELEMENT]
						,CONCAT(Left(Requirementcode,Charindex('-',Requirementcode)), SUBSTRING(Right(Requirementcode,LEN(Requirementcode)-LEN(Left(Requirementcode,Charindex('-',Requirementcode)))), charindex('-',Right(Requirementcode,LEN(Requirementcode)-LEN(Left(Requirementcode,Charindex('-',Requirementcode)))))+1, LEN(Requirementcode))) AS RequirementCode
						,JTM.JobTitleText as title
						,RequirementJobDescription as [job!1!description!CDATA]
						,rad.CountryShortName as country
						,rad.CityName as city
						,rad.StateName as state
						,rad.ZIPCode as postalcode
						,'Rangam Consultants Inc.' as company
						,rm.CreatedDate as date
						,CM.CategoryName as [job!1!category!CDATA]
						,ISNULL(UM.UserEmail,'--') as [job!1!email!CDATA]
						,ISNULL(ISNULL(UM.WorkPhone,UM.CellPhone),0) AS [job!1!phone!CDATA]
						,rad.Address1 as address
						,JType.JobTypeText as jobtype
						,'' as experience
						,'' as education
						,CASE WHEN PTM.PayRateTypeID=5 THEN 'Annually' ELSE  ptm.PayRateTypeText END as compensation_interval
						,rpt.PayRateToCandidate as compensation_min
						,rpt.PayRateToCandidate as compensation_max
						,'USD' as compensation_currency
						,'<a href="'+ @SiteURL + CAST(RM.RequirementID AS Varchar(30)) +  '?pid=7' + '">' + CONCAT(Left(Requirementcode,Charindex('-',Requirementcode)), SUBSTRING(Right(Requirementcode,LEN(Requirementcode)-LEN(Left(Requirementcode,Charindex('-',Requirementcode)))), charindex('-',Right(Requirementcode,LEN(Requirementcode)-LEN(Left(Requirementcode,Charindex('-',Requirementcode)))))+1, LEN(Requirementcode))) + '</a>' AS [job!1!url!CDATA]
					FROM RequirementMaster RM WITH(NOLOCK)
					INNER JOIN ClientMaster client WITH(NOLOCK)
						ON client.ClientID=RM.ClientID
					INNER JOIN JobTitleMaster JTM WITH(NOLOCK)
						ON JTM.JobTitleID=RM.JobTitleID
					LEFT join RequirementLocation RL WITH(NOLOCK)
						ON RL.RequirementID=RM.RequirementID
					LEFT JOIN Beta_vw_AddressDetail RAD WITH(NOLOCK)
						ON RAD.AddressID=RL.AddressID
					LEFT JOIN CategoryMaster CM WITH(NOLOCK)
						ON CM.CategoryID=RM.CategoryID
					INNER JOIN JobTypeMaster JType WITH(NOLOCK)
						ON JType.JobTypeID=RM.JobTypeID
					INNER JOIN  RequirementStatusTxn RST WITH(NOLOCK)
						ON rst.RequirementID=RM.RequirementID
					LEFT JOIN RequirementRate RPT	WITH(NOLOCK)
						ON RPT.RequirementID=RM.RequirementID
					LEFT JOIN PayRateTypeMaster PTM WITH(NOLOCK)
						ON PTM.PayRateTypeID=RPT.PayRateTypeID
					LEFT JOIN RequirementUserTxn RUTXN WITH (NOLOCK) 
						ON RUTXN.RequirementID = RM.RequirementID
					LEFT JOIN UserMaster UM WITH (NOLOCK)
						ON UM.UserID = RUTXN.TeamLead
					WHERE RST.StatusID = 1
					--and rm.IsJobPostInZipRecruiter=1
	
		FOR XML EXPLICIT

		SET NOCOUNT OFF;
	END TRY       
		BEGIN CATCH
			EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

