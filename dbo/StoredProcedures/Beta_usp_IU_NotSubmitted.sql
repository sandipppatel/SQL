
CREATE PROCEDURE [Beta_usp_IU_NotSubmitted]
--================================================
-- Author		: Haresh Kyada
-- Created On	: 11/13/2018
-- Description	: [Beta_usp_IU_NotSubmitted]
--================================================
	
@NotSubmittedID      INT          = 0,
@NotSubmittedComment VARCHAR(MAX) = NULL,
@ReasonID INT=0,
@SelectionID         INT          = 0,
@UserID              INT          = 0,
@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
			 IF @ReasonID=0
				BEGIN
					SET @ReasonID=NULL
				END
    SET NOCOUNT ON
    DECLARE @ID INT
    DECLARE @MultipleSelectionID INT= 0
    BEGIN TRAN;
	
		EXEC [dbo].[Beta_usp_IU_MultipleSelection]
			0,
			8, -- Not Submitted Action Id
			@UserID,
			@SelectionID,
			@CompanyID,
			@MultipleSelectionID OUTPUT;
             
		IF(NOT EXISTS
		  (
			   SELECT 1
			   FROM [dbo].NotSubmittedMaster WITH (NOLOCK)
			   WHERE MultipleSelectionID = @MultipleSelectionID AND CompanyID=@CompanyID
		  ))
			 BEGIN
				 INSERT INTO [dbo].[NotSubmittedMaster]
					(NotSubmittedComment,ReasonID,MultipleSelectionID,CompanyID)
				 VALUES
					(@NotSubmittedComment,@ReasonID,@MultipleSelectionID,@CompanyID)

				 SET @ID = IDENT_CURRENT('NotSubmittedMaster');				 
				 
			 END
		ELSE
			BEGIN
				 UPDATE [dbo].[NotSubmittedMaster]
				   SET NotSubmittedComment = @NotSubmittedComment,
				   ReasonID=@ReasonID
				 WHERE MultipleSelectionID = @MultipleSelectionID
					--AND CompanyID=@CompanyID
				 SET @ID = @NotSubmittedID
			END
		
		EXEC [dbo].[Beta_usp_IU_SingleSelection]
					8, -- Not Submitted Action Id
					@SelectionID,
					@CompanyID
		
		SELECT @ID	

		COMMIT TRAN		
		SET NOCOUNT OFF	

    END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
		ROLLBACK TRAN
	END CATCH;
END;

GO

