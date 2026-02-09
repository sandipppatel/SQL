


CREATE PROCEDURE [usp_GetAll_InterviewDetail]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 22-03-2016
-- Description	: Get All Record of Interview Details
-- Parameters	: Exec [usp_GetAll_InterviewDetail] 
						/*Parameters will pass soon*/
-- =============================================
 -- Parameters for EmploymentProjectStatusMaster Table
 @InterviewID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		
  			Select  InterviewID,					
					InterviewAppeal,
					InterviewType,
					InterviewDateTime=CONVERT(VARCHAR(10), I.InterviewDateTime, 101) +' ' + convert(VARCHAR(5),I.InterviewDateTime, 14)
					,Notes,
					IRM.InterviewResultText
					,InterviewDetailID
					,UM.DisplayUserName
					FROM InterviewDetail I WITH(NOLOCK)
						left JOIN AddressMaster AM WITH(NOLOCK) ON AM.AddressID = I.AddressID
						left JOIN PhoneTypeMaster PTM 	WITH(NOLOCK) ON PTM.PhoneTypeID = I.PhoneTypeID
						left JOIN InterviewResultMaster IRM WITH(NOLOCK) ON IRM.InterviewResultID = I.InterviewResultID
						left JOIN ClientHiringManagerMaster CHM WITH(NOLOCK) ON CHM.ClientHiringManagerID = I.ClientHiringManagerID 
						left JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = I.UserID
					WHERE 	InterviewID = @InterviewID						
  					order by InterviewDetailID desc
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

