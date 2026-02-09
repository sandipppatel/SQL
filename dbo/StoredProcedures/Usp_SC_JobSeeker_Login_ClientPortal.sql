
CREATE PROCEDURE[Usp_SC_JobSeeker_Login_ClientPortal]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 07-03-2023
-- Description:	Jobseeker Login for Client Portal
-- =============================================
@Email NVARCHAR(255) = ''
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @IsActive AS INT;

		SET @IsActive = (CASE
			WHEN EXISTS (SELECT
						1
					FROM CandidateFlag CF WITH (NOLOCK)
					LEFT JOIN CandidateMaster CM WITH (NOLOCK)
						ON CM.CandidateID = CF.CandidateID
						AND CF.FlagID IN (4)
					WHERE CM.Email = @Email) THEN 0
			ELSE 1
		END);

		SELECT TOP 1
			CM.CandidateID
		   ,ISNULL(CM.FirstName, '') + ' ' + ISNULL(CM.LastName, '') AS DisplayUserName
		   ,CM.Email
		   ,CM.Mobile
		   ,CM.ClientID
		   ,CM.CompanyID
		   ,@IsActive AS IsActive
		   ,2 AS TalentChannelID
		   ,CM.PasswordHashEncoded
		   ,CM.Salt
		FROM CandidateMaster CM WITH (NOLOCK)
		WHERE CM.Email = @Email;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

