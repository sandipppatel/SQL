CREATE FUNCTION [dbo].[CleanField]
(
 @InputFieldRecord VARCHAR(Max)
 )
RETURNS VARCHAR(Max)
AS

BEGIN
DECLARE @OutputFieldRecord VARCHAR(Max)

SET @OutputFieldRecord = RTRIM(@InputFieldRecord)  -- Trim Data

IF @OutputFieldRecord LIKE '%  %' -- spaces
BEGIN
SET @OutputFieldRecord = REPLACE(@OutputFieldRecord, '  ', '')
END
 
BEGIN
SET @OutputFieldRecord = REPLACE(@OutputFieldRecord, char(9), '') --Tab
END

BEGIN
SET @OutputFieldRecord = REPLACE(@OutputFieldRecord, char(13), '') -- Carriage return
END
 
BEGIN
SET @OutputFieldRecord = REPLACE(@OutputFieldRecord, char(10), '') -- Line feed
END
 
RETURN @OutputFieldRecord
END

GO

