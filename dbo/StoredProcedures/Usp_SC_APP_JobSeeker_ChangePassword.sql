


CREATE PROCEDURE [dbo].[Usp_SC_APP_JobSeeker_ChangePassword]
-- =============================================
-- Author:		Toseef Khilji
-- Create date: 07-DEC-2023
-- Description:	Update the change password
-- EXEC Usp_SC_APP_JobSeeker_ChangePassword 12140, 'Lw07wixrMQqbQ1ey5+9JbA==', 'Lw07wixrMQqbQ1ey5+9JbA=='
-- =============================================
@CandidateID AS INT = NULL,
@PasswordHashEncoded NVARCHAR(4000) = NULL,
@Salt NVARCHAR(2048)=NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY 
		IF EXISTS (SELECT TOP 1 CandidateID FROM CandidateMaster WITH(NOLOCK) WHERE CandidateID = @CandidateID)
		BEGIN
			Update CandidateMaster 
			SET PasswordHashEncoded = @PasswordHashEncoded,
            			Salt=CONVERT(varbinary(32), CONVERT(nvarchar(max),@Salt)) 

			WHERE CandidateID = @CandidateID;
            SELECT * FROM dbo.UDF_GetSPStatusAndMessage(1, 18)
		END;
		ELSE
        SELECT * FROM dbo.UDF_GetSPStatusAndMessage(0, 202)            
	END TRY
	BEGIN CATCH	   
	    EXEC uspErrorHandling;
        SELECT *FROM dbo.UDF_GetSPStatusAndMessage(0, 15)	
	END CATCH;
SET NOCOUNT OFF;
END

GO

