

CREATE PROCEDURE [Usp_SC_IU_UserFavouriteTxn]
-- =============================================
-- Author		:	Haresh Kyada
-- Create date	:	04/29/2022
-- Description	:	added candidate in favourite list for user based on requirement
-- exec UserFavouriteTxn 0,1654,10810,6,110
-- =============================================
@UserFavouriteTxnID INT=NULL,
@RequirementID  INT=NULL,
@CandidateID INT=NULL,
@UserID  INT=NULL

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		
		IF EXISTS (SELECT 1 FROM UserFavouriteTxn txn WITH(NOLOCK) 
							WHERE RequirementID=@RequirementID 
								AND CandidateID=@CandidateID
								AND UserID=@UserID)
			BEGIN
				DELETE FROM UserFavouriteTxn WHERE RequirementID=@RequirementID 
								AND CandidateID=@CandidateID
								AND UserID=@UserID
				SELECT -1;
			END
		ELSE
			BEGIN
				IF(@RequirementID>0 AND @CandidateID>0 AND @UserID>0) AND NOT EXISTS(SELECT 1 FROM UserFavouriteTxn txn WITH(NOLOCK) 
							WHERE RequirementID=@RequirementID 
								AND CandidateID=@CandidateID
								AND UserID=@UserID)
					BEGIN
						INSERT INTO [dbo].[UserFavouriteTxn]
							(RequirementID
							,CandidateID
							,UserID
							,CreatedDate
							)
						VALUES(
							@RequirementID
							,@CandidateID
							,@UserID
							,GETDATE()
							)	
						SET @UserFavouriteTxnID = IDENT_CURRENT('UserFavouriteTxn')
						SELECT @UserFavouriteTxnID												
					END
				ELSE
					BEGIN
						SELECT 0
					END
			END			
	END TRY
	BEGIN CATCH
		SELECT 0;
		EXEC dbo.Usperrorhandling;             
	END CATCH;
END;

GO

