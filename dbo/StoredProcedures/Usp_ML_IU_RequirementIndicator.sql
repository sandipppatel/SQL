CREATE PROCEDURE [Usp_ML_IU_RequirementIndicator]
-- ===========================================================================
-- Author:		Sandip Patel
-- Create date:	16-Sep-2020
-- Description:	Insert Update Manual score for Requirement Indicator
-- ===========================================================================
-- Add the parameters for the stored procedure here
@RequirementID INT   = 0,
@AFIScore      DECIMAL = 0.0,
@NFIScore      DECIMAL = 0.0,
@DFIScore      DECIMAL = 0.0,
@TAIScore      DECIMAL = 0.0
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;
         DECLARE @RIID INT= 0;	
         -- Insert statements for procedure here
         BEGIN TRY

	   -- --Select * from Client WITH(NOLOCK) Where ShortName = 'bms'
	   -- IF EXists(Select 1 from RequirementMaster Rmts WiTH(NOLOCK) Where Rmts.ClientID in (39,106,153,254))  
	   -- BEGIN
		  --set  @AFIScore = (Rand()*(95-85))+85
		  --set  @TAIScore = (Rand()*(95-85))+85
	   -- END 

		  --BEGIN TRANSACTION;

             IF NOT EXISTS
             (
                 SELECT 1
                 FROM RequirementIndicator WITH (NOLOCK)
                 WHERE RequirementID = @RequirementID
             )
                 BEGIN
                     INSERT INTO RequirementIndicator
                     (RequirementID,
                      AAI,
                      NAI,
                      DAI,
                      TAI,
                      ScoreDate
                      --CreatedBy
                     )
                     VALUES
                     (@RequirementID,
                      @AFIScore,
                      @NFIScore,
                      @DFIScore,
                      @TAIScore,
                      GETDATE()
                      --@CreatedBy
                     );
                     SET @RIID = @RequirementID;
                 END;
             ELSE
                 BEGIN
                     
                     UPDATE RequirementIndicator
                       SET
                           AAI = @AFIScore,
                           NAI = @NFIScore,
                           DAI = @DFIScore,
						   ScoreDate = GETDATE(),
						   TAI = @TAIScore
                     WHERE RequirementID = @RequirementID;
                     SET @RIID = @RequirementID;
                     
                 END;

		  --COMMIT TRANSACTION;
    --         IF @@TRANCOUNT = 0 
			 --BEGIN		  
				SELECT @RIID;
			 --END

         END TRY
         BEGIN CATCH
             --IF @@TRANCOUNT > 0
             --    BEGIN
             --        ROLLBACK TRANSACTION;
             --    END;
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

