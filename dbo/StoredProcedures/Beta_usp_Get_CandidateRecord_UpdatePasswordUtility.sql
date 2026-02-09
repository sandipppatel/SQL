
CREATE PROCEDURE [Beta_usp_Get_CandidateRecord_UpdatePasswordUtility]
-- =============================================
-- Author:		Shailesh Desai
-- Description:	To Update Candidate Password

-- Add the parameters for the stored procedure here


AS
BEGIN
	BEGIN TRY
				
		SET NOCOUNT ON

		DECLARE @ID INT=0
		BEGIN

			-- All Candidate

			--SELECT TOP 50 CM.CandidateID, CM.Email,CM.Password
			--FROM CandidateMaster CM WITH(NOLOCK)
			--WHERE Email is not null AND Email <> '' 
			--AND (PasswordHashEncoded IS NULL OR PasswordHashEncoded = '' OR Salt IS NULL OR Salt = '')  
			--AND ([Password] is not null AND [Password] <> '')
				

			-- Hired Candidate

			--SELECT TOP 50 CM.CandidateID, CM.Email,CM.Password 
			--FROM Selection S WITH(NOLOCK) 
			--INNER JOIN SingleSelection SS WITH(NOLOCK) ON S.SelectionID = SS.SelectionID 
			--INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID 
			--INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID 
			--INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID 
			--INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID 
			--WHERE SS.ActionID = 7 
			--AND MS.ActionTaken = 7 
			--AND OAM.HiringStatusID = 2 
			--AND CM.Email is not null 
			--AND CM.Email <> '' 
			--AND(CM.PasswordHashEncoded IS NULL OR CM.PasswordHashEncoded = '' OR CM.Salt IS NULL OR CM.Salt = '') 
			--AND(CM.Password is not null AND CM.Password <> '') 

			--User Master

			--SELECT TOP 50 UM.UserID AS CandidateID, UM.UserEmail AS Email,UM.Password 
			--FROM USERMASTER UM WITH(NOLOCK) 
			--WHERE UM.UserEmail is not null 
			--AND UM.UserEmail <> '' 
			--AND(UM.PasswordHashEncoded IS NULL OR UM.PasswordHashEncoded = '' OR UM.Salt IS NULL OR UM.Salt = '') 
			--AND(UM.Password is not null AND UM.Password <> '')
			--AND UM.isactive = 1

			--HiredCandidateCHKList
			SELECT TOP 50 HC.HiredCandidateCHKLID AS CandidateID, HC.UserName AS Email,HC.PassWord AS Password
			 from HiredCandidateCHKList HC WITH(NOLOCK)
			 WHERE (PasswordHashEncoded IS NULL OR PasswordHashEncoded = '' OR Salt IS NULL OR Salt = '')  
			AND ([PassWord] is not null AND [PassWord] <> '')


			----ClientHiringManagerMaster
			--SELECT TOP 50 CM.ClientHiringManagerID AS CandidateID, CM.Email,CM.Password
			--from ClientHiringManagerMaster CM WITH(NOLOCK) 
			--WHERE (PasswordHashEncoded IS NULL OR PasswordHashEncoded = '' OR Salt IS NULL OR Salt = '')  
			--AND ([PassWord] is not null AND [PassWord] <> '')
			 
	END
	SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

