CREATE PROCEDURE [USP_IU_AI_ExceptionLog] 
--=====================================================
--Author	    : Sunil Jadhav
--Created ON	: 10 June 2022
--Description	: Error log for AI team 
--Parameters	: ----------------------
--Change History
--Sr,No         Name                   Date              CAB ID/Reason                       Changes 
--    1      Anugrah Shrivastava    22 August 2023   Added ISNULL condition in UPDATE query	Will update only those parameters which are passed
--	  2)     Sunil Jadhav           26 Nov 2023      Updated logic To tunne the performance           to avoid unnessesory reads in where condition
--======================================================
--DECLARE
@ExceptionModule  VARCHAR (100)  =NULL,
@ExceptionMessage  VARCHAR(1500) =NULL,
@ReferenceTable    VARCHAR (255) =NULL,
@ReferenceID       INT           =NULL,
@ExceptionSeverity VARCHAR (10)  =NULL
   
AS
  	BEGIN TRY
  		BEGIN
  			SET NOCOUNT ON;

			INSERT INTO AIExceptionLog(
			                             ExceptionModule,
										 ExceptionMessage,
										 ExceptionDate, 
										 ReferenceTable,   
										 ReferenceID ,     
										 ExceptionSeverity										
			                             )
								VALUES (
								       @ExceptionModule, 
									   @ExceptionMessage,
									   GETDATE(),
									   @ReferenceTable,   
									   @ReferenceID ,     
									   @ExceptionSeverity 
									   )


  			SET NOCOUNT OFF;
  
  		END
  	END TRY
  
  	BEGIN CATCH
  		EXEC uspErrorHandling
     END CATCH;

GO

