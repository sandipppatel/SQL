
CREATE FUNCTION [dbo].[udf_Strip_Resume_Section] (@Candidate_ID INT)
/**************************************************************************** 
Name of Author  :   Anugrah Shrivastava
Created on		:	06/05/2022
Purpose         :   The Purpose to this function is to extract resume section from whole HTML content. 

Change History:
		Name				Date					     Reason
Anugrah Shrivastava		 10/05/2022			Added Condition for Yahoo Resumes
Anugrah Shrivastava		 11/05/2022			Fixed condition for 'hotjob' resumes
Anugrah Shrivastava		 24/06/2022			Added OR condition for career builder resume
***************************************************************************************/ 
--Parameters		:	Candidate_ID
RETURNS VARCHAR(MAX)
AS
BEGIN
DECLARE @HTML VARCHAR(MAX)
DECLARE @Start INT
DECLARE @Length INT
DECLARE @S INT
DECLARE @E INT
DECLARE @End INT
SELECT @HTML =  HTMLRESUMECONTENT FROM DISPLAYCANDIDATERESUME WITH (NOLOCK) WHERE CandidateID = @Candidate_ID

IF LEN(@HTML) = 0
	RETURN 'Resume not found!'

IF CHARINDEX('Forward CV: Email - CareerBuilder India',@HTML) > 0 OR CHARINDEX('Forward Resume: Email - CareerBuilder.com',@HTML) > 0  OR CHARINDEX('HotJobs',@HTML) > 0
	BEGIN
		SET @Start = CHARINDEX('<div id="resume" align="center">',@HTML)

		IF @Start = 0
			SET @Start = CHARINDEX('<div align="center" id="resume">',@HTML)

		IF @Start = 0
			SET @Start = CHARINDEX('<div id="resume"',@HTML)

		IF @Start = 0
			SET @Start = CHARINDEX('<DIV style="TEXT-ALIGN: center" id=resume>',@HTML)
			

		IF @Start = 0
			RETURN @HTML

		SET @S = @Start + 1

		SET @S = CHARINDEX('<div ',@HTML,@S)
		SET @E = CHARINDEX('</div>', @HTML,@Start)

		WHILE @S < @E and not @S = 0
			BEGIN	
				SET @S = CHARINDEX('<div',@HTML,@S+1)
				SET @E = CHARINDEX('</div>', @HTML,@E+1)
			END
		SET @Length = @E - @Start + 6
		RETURN SUBSTRING(@HTML,@Start,@Length)
	END

ELSE IF CHARINDEX('This resume has been forwarded to you at the request of Monster',@HTML) > 0
	BEGIN
		SET @Start = CHARINDEX('<html', @HTML)
		IF @Start = 0
			RETURN @HTML

		SET @Start = CHARINDEX('<html>', @HTML,@Start)
		IF @Start = 0
			RETURN @HTML

		SET @End = CHARINDEX('</html>', @HTML,@Start)

		SET @Length = @End - @Start + 7
			RETURN SUBSTRING(@HTML,@Start,@Length)
	END
ELSE
	RETURN @HTML

RETURN @HTML
END

GO

