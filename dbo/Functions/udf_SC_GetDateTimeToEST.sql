CREATE FUNCTION [dbo].[udf_SC_GetDateTimeToEST] 

--=============================================================================== 
--Name of Author: vishakha thorave
--Created Date	: 2/23/2022
--Purpose       : The Purpose of this function is to get EST date and time. 
--Parameters    : SELECT DBO.udf_GetDateTimeToEST('1','0','AM','India Standard Time')
--===============================================================================
 --DECLARE
 (@Hour varchar(10) = NULL,
  @Min VARCHAR(10) = NULL,
  @Meridian VARCHAR(10) = NULL,
  @TIMEFORMAT VARCHAR(50) = NULL)

RETURNS VARCHAR(10)
AS
     BEGIN
         DECLARE @DT VARCHAR (50) = NULL
         --DECLARE @GETUTCDATE DATETIME= @GETDATE;
		 DECLARE @Dtime varchar(50) = 0
		

		 SELECT @Dtime = CONCAT(CONVERT(date, getdate()),' ' ,@HOUR,':',@Min,'',@Meridian)
         
				SELECT @DT = CONVERT(VARCHAR,CONVERT(TIME, SWITCHOFFSET(CONVERT(DATETIMEOFFSET, @Dtime),TimeOffset)),100)				
				FROM CountryTimeZone
			  WHERE TimeFormat = @TimeFormat
       SET @DT =  Stuff(@DT, Len(@DT)-1, 0, ' ')

		-- SELECT @DT
         RETURN @DT;
     END;

GO

