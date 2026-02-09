
CREATE PROCEDURE [Beta_usp_IU_Rejected]
--==========================================
-- Author		: Haresh
-- Created On	: 01/03/2015
-- Description	: [Beta_usp_IU_Rejected]
--==========================================	
@RejectedID INT=0
,@RejectedComment VARCHAR(MAX)=NULL
,@RejectedFromAction INT=0	
,@ReasonID INT=0
,@UserID INT=0
,@SelectionID INT=0		
,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
			
			IF @ReasonID=0
				BEGIN
					SET @ReasonID=NULL
				END

             SET NOCOUNT ON;
             DECLARE @ID INT;
             DECLARE @MultipleSelectionID INT= 0;
             BEGIN TRAN;
             --MULTIPLE SELECTION LOG
            EXEC [dbo].[Beta_usp_IU_MultipleSelection]
				0,
				9, -- Rejected Action Id
				@UserID,
				@SelectionID,
				@CompanyID,
				@MultipleSelectionID OUTPUT;		  
			--=================================
             
			IF(NOT EXISTS (SELECT 1 
							FROM [dbo].RejectedMaster WITH(NOLOCK) 
							WHERE MultipleSelectionID = @MultipleSelectionID AND CompanyID=@CompanyID)) 
				BEGIN
					INSERT INTO [dbo].[RejectedMaster]
					(						
						RejectedComment,
						RejectedFromAction,
						ReasonID,
						MultipleSelectionID,
						CompanyID
					)
					VALUES
					(						
						@RejectedComment,
						@RejectedFromAction,
						@ReasonID,
						@MultipleSelectionID,
						@CompanyID
					)
					SET @ID = IDENT_CURRENT('RejectedMaster')
				END	
			ELSE
				BEGIN
					SELECT @RejectedID=RejectedID 
							FROM [dbo].RejectedMaster WITH(NOLOCK) 
							WHERE MultipleSelectionID = @MultipleSelectionID AND CompanyID=@CompanyID

					UPDATE [dbo].[RejectedMaster]
						SET RejectedComment = @RejectedComment,
							RejectedFromAction = @RejectedFromAction,
							ReasonID=@ReasonID,
							MultipleSelectionID = @MultipleSelectionID
						WHERE MultipleSelectionID = @MultipleSelectionID AND CompanyID=@CompanyID
					SET @ID = @RejectedID
				END	
				
			 ----========Single Selection===============================
			EXEC [dbo].[Beta_usp_IU_SingleSelection]
				9, -- Rejected Action ID
				@SelectionID
				,@CompanyID
			----========================================================
            SELECT @ID;
            COMMIT TRAN;					
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		  IF @@TRANCOUNT > 0
			 BEGIN
				    ROLLBACK TRAN
			 END
		--SELECT 0;
		EXEC uspErrorHandling
	END CATCH;
END

GO

