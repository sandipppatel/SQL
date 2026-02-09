

CREATE PROCEDURE [Beta_Usp_Bulk_Import_Profile_Report]
-- =============================================
--		Author : Srishti Gaur
-- Create date : 09-10-2023
-- Description : Beta_Usp_Bulk_Import_Profile_Report @StartDate = CAST('2023-09-28' as date) , @EndDate  = CAST('2023-10-11' as date)
--Change History
--Date		Name	reason for change
--20-10-2023	Srishti Gaur Added removed BEtween and using <=, >= to match the report. Bug reported by QA
--09-11-2023    Srishti Gaur Added pagination .Bug reported by QA
--09-12-2024    Added 2nd query for Export option on 12th Sep 2024 to fix 404 error at Bulk Import Profile Report
--==============================================
 @StartDate datetime = NULL
, @EndDate datetime = NULL
, @PageNo int = 1
, @PageSize int = 10
, @CompanyID tinyint = 0
, @IsExport bit = 0 
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	select @StartDate = CAST(@StartDate as date) , @EndDate  = CAST(@EndDate  as date)

	IF(@IsExport > 0)
		BEGIN
			SELECT
			  ERM.EmailFrom,
			  SUM(CASE WHEN CT.CreatedStatus = 1 THEN 1 ELSE 0 END) AS ProfileCreated,
			  SUM(CASE WHEN CT.CreatedStatus = 0 THEN 1 ELSE 0 END) AS ProfileNotCreated,
			  COUNT(*) AS TotalProfileReceived
			FROM EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
			INNER JOIN EmailReceiveFromSvcAttachment EA WITH (NOLOCK) ON EA.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
			INNER JOIN CreatedProfilesTxn CT WITH (NOLOCK) ON CT.EmailReceiveFromSVCAttachmentID = EA.EmailReceiveFromSVCAttachmentID
			WHERE ERM.Emailto = 'createprofilesp@rangam.com'
			AND CAST(ERM.EmailReceiveDate as DATE)>= CAST(@StartDate as DATE) 
			AND CAST(ERM.EmailReceiveDate as DATE)<= CAST(@EndDate as DATE) 
			GROUP BY ERM.EmailFrom
			ORDER BY ERM.EmailFrom

			--Added by Drashti on 12th Sep 2024	to fix 404 error at Bulk Import Profile Report
			SELECT
			  CT.CandidateID AS CandidateID,
			  ERM.EmailReceiveFromSvcID AS EmailReceiveID,
			  ERM.EmailFrom AS EmailFrom,
			  ERM.EmailSubject AS EmailSubject,
			  ERM.EmailReceiveDate AS EmailReceiveDate,
			  EA.EmailReceiveFromSvcAttachmentID AS EmailAttachmentID,
			  EA.AttachmentName AS AttachmentName,
			  CT.CreateProfilesTxnID AS ProfileTxnID,
			  CT.CreatedDate AS ProfileCreateDate,
			  CT.CreatedStatus,
			  Count(1) Over() TotalCount,
			  (CASE WHEN CT.CreatedStatus = 1 THEN 'Profile Created' WHEN CT.CreatedStatus = 2 THEN 'Profile Exists' ELSE 'Profile Not Created' END)AS ProfileCreateStatusName
			FROM EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
			INNER JOIN EmailReceiveFromSvcAttachment EA WITH (NOLOCK)
			  ON EA.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
			INNER JOIN CreatedProfilesTxn CT WITH (NOLOCK)
			  ON CT.EmailReceiveFromSVCAttachmentID = EA.EmailReceiveFromSVCAttachmentID
			WHERE ERM.Emailto = 'createprofilesp@rangam.com'
			AND CAST(ERM.EmailReceiveDate as DATE)>= CAST(@StartDate as DATE) 
			AND CAST(ERM.EmailReceiveDate as DATE)<= CAST(@EndDate as DATE) 
			ORDER BY CT.CandidateID DESC;
		END
	ELSE
		BEGIN
			SELECT
			  ERM.EmailReceiveFromSvcID AS EmailReceiveID,
			  ERM.EmailFrom AS EmailFrom,
			  ERM.EmailSubject AS EmailSubject,
			  ERM.EmailReceiveDate AS EmailReceiveDate,
			  EA.EmailReceiveFromSvcAttachmentID AS EmailAttachmentID,
			  EA.AttachmentName AS AttachmentName,
			  CT.CreateProfilesTxnID AS ProfileTxnID,
			  CT.CandidateID AS CandidateID,
			  CT.CreatedDate AS ProfileCreateDate,
			  CT.CreatedStatus,
			  Count(1) Over() TotalCount,
			  (CASE WHEN CT.CreatedStatus = 1 THEN 'Profile Created' WHEN CT.CreatedStatus = 2 THEN 'Profile Exists' ELSE 'Profile Not Created' END)AS ProfileCreateStatusName
			FROM EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
			INNER JOIN EmailReceiveFromSvcAttachment EA WITH (NOLOCK)
			  ON EA.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
			INNER JOIN CreatedProfilesTxn CT WITH (NOLOCK)
			  ON CT.EmailReceiveFromSVCAttachmentID = EA.EmailReceiveFromSVCAttachmentID
			WHERE ERM.Emailto = 'createprofilesp@rangam.com'
			AND CAST(ERM.EmailReceiveDate as DATE)>= CAST(@StartDate as DATE) 
			AND CAST(ERM.EmailReceiveDate as DATE)<= CAST(@EndDate as DATE) 
			ORDER BY CT.CandidateID DESC
			OFFSET (@PageNo - 1) * @PageSize ROWS
			FETCH NEXT @PageSize ROWS ONLY;
		END

    SET NOCOUNT OFF
  END TRY

  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;

END;

GO

