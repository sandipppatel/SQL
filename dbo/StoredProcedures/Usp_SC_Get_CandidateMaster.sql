
CREATE PROCEDURE [Usp_SC_Get_CandidateMaster]
-- =============================================
-- Author:		Vaibahvi Raval
-- Create date:	2017-12-11
-- Description:	UserMaster for individual UserID
-- Parameters:		Exec Usp_SC_Get_CandidateMaster  @CandidateID=0, @Email = NULL
-- =============================================
-- Add the parameters for the stored procedure here
@CandidateID INT          = 0,
@Email       VARCHAR(255) = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT cm.CandidateID,
                    cm.Email,
                    cm.Password,
                    cm.FirstName+' '+cm.LastName AS DisplayUserName,
                    cm.Mobile,
                    cm.CompanyID,
					cm.Salt,
                    CONVERT( VARCHAR(10), RemoteUserLogin.StartDate, 101) AS StartDate,
                    CONVERT( VARCHAR(10), RemoteUserLogin.EndDate, 101) AS EndDate
             FROM CandidateMaster cm WITH (NOLOCK)
                  LEFT OUTER JOIN RemoteUserLogin WITH (NOLOCK) ON cm.CandidateID = RemoteUserLogin.UserID
             WHERE cm.CandidateID = @CandidateID
                   OR (cm.Email = @Email
                       AND IsRAR = 0);
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

