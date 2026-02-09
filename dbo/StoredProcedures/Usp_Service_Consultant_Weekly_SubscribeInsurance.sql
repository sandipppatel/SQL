CREATE PROCEDURE [dbo].[Usp_Service_Consultant_Weekly_SubscribeInsurance]
/*
	-- =============================================
		Author		: Shailesh Desai
		Updated On	: 16/02/2021
		Description	: Summary of Consultant Subscribe for Insurance within a week. 
		Parameters	: Exec [Usp_Service_Consultant_Weekly_SubscribeInsurance]
	-- =============================================
*/
AS
BEGIN
	BEGIN TRY
		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON;

		DECLARE @tableHTML nvarchar(MAX)
		DECLARE @Table NVARCHAR(MAX) = ''
		DECLARE @SiteUrl VARCHAR(500)
		SELECT @SiteUrl=keyvalue FROM AppConfig WITH(NOLOCK) WHERE CompanyID=1 AND KeyText='SiteUrl'

		SELECT  ITM.InsuranceName
				,CPT.CreatedDate								
				,HIM.HealthInsuranceName				
				,CM.CandidateID
				,ISNULL(nullif(CONCAT(CM.FirstName,' ',NULLIF(CONCAT(CM.LastName,' '),' ')),''),CM.Email) AS CandidateName
				,RM.RequirementCode
				,RM.RequirementID
				,COUNT(0) OVER() AS TotalCount  
				INTO #tmp
			From CandidatePlanTxn CPT WITH(NOLOCK)				
			INNER JOIN InsurancePlan IP WITH(NOLOCK) ON IP.InsurancePlanID = CPT.InsurancePlanID
			INNER JOIN InsuranceTypeMaster ITM  WITH(NOLOCK) ON ITM.InsuranceTypeID = IP.InsuranceTypeID
			INNER JOIN HealthInsuranceMaster HIM  WITH(NOLOCK) ON HIM.HealthInsuranceID = IP.HealthInsuranceID
			INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = CPT.CandidateID
			INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID = CPT.SelectionID
			INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
			WHERE CPT.CompanyID = 1
			and CAST(CPT.CreatedDate as DATETIME) BETWEEN CAST(GETDATE()-7 as DATETIME) and CAST(GETDATE() AS DATETIME)
			ORDER BY 1 DESC


			IF (SELECT COUNT(0) FROM #tmp) > 1
				BEGIN
					SELECT @Table = @Table +'<tr style="background-color: #ffffff;">' +	
					'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;"><a href="'+@SiteUrl+'/Candidate/Details/'+ltrim(rtrim(str(CandidateID)))+'">'+ CandidateName+ '</td>' +
					'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ InsuranceName + '</td>' +			
						'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ HealthInsuranceName + '</td>' +
						'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;"><a href="'+@SiteUrl+'/Requirement/Details/'+ltrim(rtrim(str(RequirementID)))+'">' + RequirementCode+ '<a></td>' +
						'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ Convert(Varchar(50),CreatedDate, 110) + '</td>' +
						'</tr>'
					FROM #tmp
			
					SET @tableHTML =
						N'<table border="1"align="center" cellpadding="2" cellspacing="0" style=”color:purple;font-family:arial,helvetica,sans-serif;text-align:center;" >' +
						N'<tr style ="font-size: 14px;font-weight: normal;background: #b9c9fe;">
						<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Candidate Name</th>
						<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Insurance</th>
						<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Health Insurance</th>
						<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Requirement Code</th>
						<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Created Date</th> 
						</tr>' + @Table +	N'</table>'
				
					SELECT @tableHTML as html
				END
		
		DROP TABLE #tmp

			SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

