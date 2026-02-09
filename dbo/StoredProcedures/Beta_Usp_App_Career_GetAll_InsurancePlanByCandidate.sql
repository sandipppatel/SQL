

CREATE PROCEDURE [Beta_Usp_App_Career_GetAll_InsurancePlanByCandidate]
	-- =============================================
-- Author		: Surbhi Yadav
-- Create date	: 08-06-2021
-- Description	: Get All Record of dbo.InsurancePlan By Candidate
-- Parameters	: Exec [Beta_Usp_App_Career_GetAll_InsurancePlanByCandidate] 1242562,10952003
-- =============================================
--DECLARE	
@CandidateID INT = 0
,@SelectionID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @DownloadURL  VARCHAR(200)= NULL;
             SELECT @DownloadURL = URLName
             FROM WebsiteURL WITH (NOLOCK) WHERE URLID = 10
		
		DECLARE @ClientID INT=0,@Year INT=0
		SET @ClientID=(SELECT RM.ClientID FROM Selection S WITH(NOLOCK) 
		LEFT JOIN RequirementMaster RM ON S.RequirementID=RM.RequirementID WHERE S.SelectionID=@SelectionID)

		SET @Year=(SELECT DATEPART(year, GETDATE()));

		;WITH CTE AS (
		SELECT CPT.CandidatePlanTxnID
				--,ITM.InsuranceName
				--,HIM.HealthInsuranceID
				,HIM.HealthInsuranceName 
				,CPT.CreatedDate
				,CASE WHEN CPT.IsEnrollorDecline > 0 THEN 'Enrolled' ELSE 'Declined' END AS PlanType
				,CPT.CandidateID
				,CPT.SelectionID
				,CONVERT( VARCHAR(200),@DownloadURL ) +  'Candidateid='+ CONVERT(VARCHAR(20), @CandidateID)+ '&Selectionid='+ CONVERT(VARCHAR(20), @Selectionid )+ '&cptnxid='+ CONVERT(VARCHAR(20), CPT.CandidatePlanTxnID ) AS DownloadURL
				,IP.InsurancePlanID
				,IP.year as [Year]
		FROM CandidatePlanTxn CPT WITH(NOLOCK)
		INNER JOIN InsurancePlan IP WITH(NOLOCK) ON IP.InsurancePlanID = CPT.InsurancePlanID
		INNER JOIN InsuranceTypeMaster ITM  WITH(NOLOCK) ON ITM.InsuranceTypeID = IP.InsuranceTypeID
		INNER JOIN HealthInsuranceMaster HIM  WITH(NOLOCK) ON HIM.HealthInsuranceID = IP.HealthInsuranceID
		
		LEFT JOIN EmploymentMaster EM WITH(NOLOCK) ON  EM.CandidateID=CPT.CandidateID
		LEFT  JOIN EmploymentOfferAcceptedTxn EOAT WITH(NOLOCK) ON  EOAT.EmploymentMasterID= EM.EmploymentMasterID
		LEFT JOIN Employment E WITH(NOLOCK) ON EOAT.EmploymentOATXNID=E.EmploymentOATXNID
		LEFT JOIN Selection S WITH(NOLOCK) ON CPT.CandidateID=S.CandidateID
		WHERE CPT.CandidateID = @CandidateID AND CPT.SelectionID = @SelectionID
		AND ((@ClientID=110 AND IP.ConsultantType=1) OR (@ClientID<>110 AND IP.ConsultantType=2))
		AND (((E.EmploymentType=0 OR E.EmploymentType IS NULL) AND IP.EmploymentType=1) OR (E.EmploymentType<>0 AND E.EmploymentType=IP.EmploymentType))
		AND IP.Year>=@Year
			
		UNION  

		SELECT CPT.CandidatePlanTxnID
				--,ITM.InsuranceName
				--,HIM.HealthInsuranceID
				,'-' AS HealthInsuranceName 
				,CPT.CreatedDate
				,CASE WHEN CPT.IsEnrollorDecline > 0 THEN 'Enroll' ELSE 'Decline' END AS PlanType
				,CPT.CandidateID
				,CPT.SelectionID
				,CONVERT( VARCHAR(200),@DownloadURL ) +  'Candidateid='+ CONVERT(VARCHAR(20), @CandidateID)+ '&Selectionid='+ CONVERT(VARCHAR(20), @Selectionid )+ '&cptnxid='+ CONVERT(VARCHAR(20), CPT.CandidatePlanTxnID ) AS  DownloadURL
				,0 as InsurancePlanID
				,CPT.year as [Year]
		FROM CandidatePlanTxn CPT WITH(NOLOCK)		
		WHERE CandidateID = @CandidateID AND SelectionID = @SelectionID	AND InsurancePlanID = 0	
			AND CPT.Year>=@Year)
			
			SELECT ROW_NUMBER() OVER(ORDER BY CandidatePlanTxnID ASC) AS RowNum
				,* 
			FROM CTE	
			Order by Year DESC
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

