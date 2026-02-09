
/****** Object:  StoredProcedure [dbo].[Usp_SC_IU_JobCollectionScore]    Script Date: 2/18/2022 6:11:59 PM ******/
CREATE PROCEDURE[Usp_SC_IU_JobCollectionScore]
-- =============================================
-- Author:		Sunil Patel
-- Create date:	16-02-2022
-- Description:	Update Job .
-- exec Usp_SC_U_JobCollection 6715176,50,70
-- =============================================
@JobCollectionID int,
@JAI decimal (5,2) = NULL,
@LAI decimal (5,2) = NULL,
@CreatedBy int = NULL,
@ClientID INT = NULL,
@ModifyClick int= 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		BEGIN TRANSACTION;

		 IF EXISTS (Select 1 from JobCollectionScore Where JobCollectionID =@JobCollectionID)
		 BEGIN
				 UPDATE [dbo].[JobCollectionScore]					
				SET 
				[PAI] = @JAI
				,[LAI] =  @LAI
				,[ScoreDate] =  getdate()
				WHERE 
					JobCollectionID = @JobCollectionID
				
		 END
		 ELSE
		 BEGIN
				INSERT INTO [dbo].[JobCollectionScore]
				   ([JobCollectionID]
				   ,[PAI]
				   ,[LAI]
				   ,[ScoreDate])
			 VALUES
				   (
						@JobCollectionID,
						@JAI,
						 @LAI,
						 getdate()
					)							
		END	
		--select @@ROWCOUNT
		COMMIT TRANSACTION;

		IF @ModifyClick = 0
		--INSERT INTO ScannedViewJob
			EXEC Usp_SC_I_ScannedViewJob @JobCollectionID,@CreatedBy,@ClientID,@ModifyClick
		ELSE
			EXEC USP_SC_Get_EmployerJobScanCount @ClientID

		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
	SELECT 0;
		EXEC dbo.Usperrorhandling;             
	END CATCH;
END;

GO

