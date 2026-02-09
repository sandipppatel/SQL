


CREATE PROCEDURE [Usp_SC_IU_Shortlisted]
--==============================================    
/*    
 Author  : Haresh Kyada    
 Created On : 20 JUL 2022    
 Description : insert into shotlisted or move candidate on shortlist status/stage    
 Parameters : EXEC [dbo].[Usp_SC_IU_Shortlisted]    
    
-- Revised History:    
--  Name : Sunil Patel    
-- Date : 23/09/2022    
-- DESC : Fix issue of shortlisted  not working    
        
*/
--==============================================    
@ShortlistedStatusComment VARCHAR(MAX) = NULL,
@ShortlistedStatus TINYINT = 1,
@UserID INT = 0,
@SelectionID INT = 0,
@CompanyID INT = 1
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED    
		SET NOCOUNT ON;
		DECLARE @ID INT;
		DECLARE @MultipleSelectionID INT = 0;

		DECLARE @SPUserID INT = @UserID

		-- SELECT @SPUserID=UserID FROM UserMaster WITH(NOLOCK) WHERE UserEmail IN(SELECT UserEmail FROM TalentArbor.dbo.UserMaster WITH(NOLOCK) WHERE UserID=@UserID)    


		BEGIN TRAN;

		EXEC [dbo].[USP_SC_IU_MultipleSelection] 0
												,4
												,-- Shortlisted Action    
												 @SPUserID
												,@SelectionID
												,@CompanyID
												,@MultipleSelectionID OUTPUT;

		IF NOT EXISTS (SELECT
					1
				FROM [dbo].[ShortlistedMaster] WITH (NOLOCK)
				WHERE MultipleSelectionID = @MultipleSelectionID)
		BEGIN
			INSERT INTO [dbo].[ShortlistedMaster] (ShortlistedStatusComment,
			ShortlistedStatus,
			MultipleSelectionID)
				VALUES (@ShortlistedStatusComment, @ShortlistedStatus, @MultipleSelectionID);
			SET @ID = IDENT_CURRENT('ShortlistedMaster');
		END;
		ELSE
		BEGIN
			UPDATE [dbo].[ShortlistedMaster]
			SET ShortlistedStatusComment = @ShortlistedStatusComment
			   ,ShortlistedStatus = @ShortlistedStatus
			   ,MultipleSelectionID = @MultipleSelectionID
			WHERE MultipleSelectionID = @MultipleSelectionID;
			SET @ID = 1;
		END;

		EXEC [dbo].[Usp_SC_I_JobHistoryOverview] @MultipleSelectionID
												,'Shortlisted'
												,@UserID
												,@ShortlistedStatusComment;

		EXEC [dbo].[USP_SC_IU_SingleSelection] 4 -- Shortlisted Action Id    
											  ,@SelectionID
											  ,@CompanyID;
		SELECT
			@ID;
		COMMIT TRAN;
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
		ROLLBACK TRAN;
	END CATCH;
END;

GO

