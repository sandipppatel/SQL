
CREATE PROCEDURE [Beta_usp_GetAll_InterviewDetail]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 12/11/2018
-- Description	: Get All Record of dbo.interview details log
--Parameters	: Exec [Beta_usp_GetAll_InterviewDetail] 
-- =============================================
 @InterviewID INT =0 
 ,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
  			Select InterviewID				
				,InterviewAppeal
				,InterviewType
				,InterviewDateTime=CONVERT(VARCHAR(10), I.InterviewDateTime, 101) +' ' + convert(VARCHAR(5),I.InterviewDateTime, 14)
				,Notes
				,IRM.InterviewResultID
				,IRM.InterviewResultText
				,InterviewDetailID
				,UM.DisplayUserName
				,RefDocumentName
				,ClientFeedbackDescription
				,CandidateFeedbackDescription
				,VideoLinks
				,IsCandidateCalling
				,ManagerPhone
			FROM InterviewDetail I WITH(NOLOCK)
				LEFT JOIN AddressMaster AM WITH(NOLOCK) 
					ON AM.AddressID = I.AddressID
				LEFT JOIN PhoneTypeMaster PTM 	WITH(NOLOCK) 
					ON PTM.PhoneTypeID = I.PhoneTypeID
				LEFT JOIN InterviewResultMaster IRM WITH(NOLOCK) 
					ON IRM.InterviewResultID = I.InterviewResultID
				LEFT JOIN ClientHiringManagerMaster CHM WITH(NOLOCK) 
					ON CHM.ClientHiringManagerID = I.ClientHiringManagerID 
				LEFT JOIN UserMaster UM WITH(NOLOCK) 
					ON UM.UserID = I.UserID
			WHERE 	InterviewID = @InterviewID						
				AND I.CompanyID=@CompanyID
  			ORDER BY InterviewDetailID DESC
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

