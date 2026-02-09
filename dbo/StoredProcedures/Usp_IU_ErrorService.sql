CREATE PROCEDURE [Usp_IU_ErrorService] (
 @CreateDate datetime= NULL,
@Origin varchar(250)= NULL,
@LogLevel varchar(250) = NULL,
@Message varchar(1000) = NULL,
@Exception varchar(max) = NULL,
@StackTrace varchar(max) = NULL,
@ServiceType varchar(50)=NULL
) AS
BEGIN
  INSERT INTO [dbo].[ErrorService] (
    [CreateDate]
	,[Origin] 
	,[LogLevel]
	,[Message]
	,[Exception]
	,[StackTrace]
	,[ServiceType]
  ) VALUES (
   @CreateDate
   ,@Origin
   ,@LogLevel
   ,@Message
   ,@Exception
   ,@StackTrace
   ,@ServiceType
  );
END

GO

