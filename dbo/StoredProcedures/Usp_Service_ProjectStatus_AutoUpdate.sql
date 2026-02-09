
CREATE PROCEDURE  [dbo].[Usp_Service_ProjectStatus_AutoUpdate]
--Author		: Haresh Kyada
--Created On	: 04/09/2019
--Parameters	: Exec [Usp_Service_ProjectStatus_AutoUpdate]

AS
BEGIN
	BEGIN TRY
		
		SET NOCOUNT ON

		
		
DECLARE @SiteUrl VARCHAR(500)
SELECT @SiteUrl=keyvalue FROM AppConfig WITH(NOLOCK) WHERE CompanyID=1 AND KeyText='SiteUrl'

DECLARE @bodyMsg nvarchar(max)
DECLARE @subject nvarchar(max)
DECLARE @tableHTML nvarchar(max)
DECLARE @Table NVARCHAR(MAX) = ''

	SELECT 
		RM.RequirementCode
		,CandidateName=CONCAT(CM.FirstName,' ',CM.LastName)
		,EmploymentExpectedEndDate=CONVERT(VARCHAR(12),EmploymentExpectedEndDate,101)
		,EPSD.EmploymentProjectStatusText
		,EDP.ProjectStatusComment	
		,rm.RequirementID
		,s.CandidateID
	into #tmp FROM  EmploymentEnd EE WITH (NOLOCK)
		INNER JOIN EmploymentOfferAcceptedTXN eOtxn  WITH (NOLOCK)
			ON eOtxn.EmploymentOATXNID=EE.EmploymentOATXNID
		INNER JOIN OfferAcceptedTXN  oTxn WITH (NOLOCK)
			ON oTxn.OfferAcceptedTXNID=eOtxn.OfferAcceptedTXNID
		INNER JOIN MultipleSelection MS WITH (NOLOCK)
			ON Ms.MultipleSelectionID=oTxn.MultipleSelectionID
		INNER JOIN Selection S WITH (NOLOCK)
			ON s.SelectionID=ms.SelectionID
		inner join CandidateMaster CM WITH (NOLOCK)
			ON CM.CandidateID=S.CandidateID
		inner join RequirementMaster RM WITH (NOLOCK)
			ON RM.RequirementID=S.RequirementID
		INNER JOIN EmploymentProjectStatusDetail EDP WITH (NOLOCK)
			ON EDP.EmploymentOATXNID = EE.EmploymentOATXNID
		INNER JOIN EmploymentProjectStatusMaster EPSD WITH(NOLOCK)
			ON EPSD.EmploymentProjectStatusMasterID=EDP.EmploymentProjectStatusMasterID
	WHERE CAST(EmploymentExpectedEndDate AS DATE) = CAST(GETDATE() AS DATE)
		AND EDP.EmploymentProjectStatusMasterID IN(11, 6)
		AND EDP.ProjectStatusComment like '%Automated system%'
		AND RM.ClientID<>110
	IF (SELECT COUNT(0) FROM #tmp)>1
		BEGIN
			SELECT @Table = @Table +'<tr style="background-color: #ffffff;">' +
				'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;"><a href="'+@SiteUrl+'/Front/Requirement/Details/'+ltrim(rtrim(str(RequirementID)))+'">' + RequirementCode+ '<a></td>' +
				'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;"><a href="'+@SiteUrl+'/Front/Candidate/Details/'+ltrim(rtrim(str(CandidateID)))+'">'+ CandidateName+ '</td>' +
				'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ EmploymentExpectedEndDate + '</td>' +
				'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ EmploymentProjectStatusText + '</td>' +
				'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ ProjectStatusComment + '</td>' +
				'</tr>'
			FROM #tmp
			
			SET @tableHTML =
				N'<table border="1"align="center" cellpadding="2" cellspacing="0" style=”color:purple;font-family:arial,helvetica,sans-serif;text-align:center;" >' +
				N'<tr style ="font-size: 14px;font-weight: normal;background: #b9c9fe;">
				<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Requirement Code</th>
				<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Conusltant Name</th>
				<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">End Date</th>
				<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Project Status</th>
				<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Comments</th></tr>' + @Table +	N'</table>'
				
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

