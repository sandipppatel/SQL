
CREATE FUNCTION [dbo].[Udf_SC_ProperStringforFullTextSearch](
--DECLARE @SearchString varchar(4000) = '"strategic communication""" and banking and "Backoffice"""'
@SearchString VARCHAR(4000))
RETURNS VARCHAR(4000)
AS
     BEGIN
         DECLARE @str VARCHAR(4000), @SS VARCHAR(4000)= '';
 
         IF @Searchstring IS NOT NULL
            AND @Searchstring <> '' AND @Searchstring <> '""'
             BEGIN
				-- Remove special characters ,#$%^ from the search string
				SET @SearchString = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(@SearchString, '~', ''), '#', ''), '$', ''), '%', ''), '^', '');

                 SET @SearchString = REPLACE(REPLACE(REPLACE(@SearchString, '"', ''), ')', ','), '(', ',');
                 SELECT @SS = @SS+' OR ('+dbo.udf_MakeORString(LTRIM(RTRIM(CONVERT( VARCHAR(4000), DATA))))+')'
                 FROM dbo.Split(@SearchString, ',')
                  OPTION (MAXRECURSION 0);
                 SELECT @SearchString = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(RIGHT(@SS, LEN(@SS)-4), '""', '"'), '"""', '"'), '" "', '"'), ' OR"', '"'), '"OR ', '"'),'OR (("and")) OR', ' AND ');
             END;
         ELSE
             BEGIN
                 SET @Searchstring = '""';
             END;
 
    
 
	    
         --IF CHARINDEX(' and ',@SearchString,1) >= 1 or CHARINDEX(' or ',@SearchString,1) >= 1
         --BEgin 
         --	SET  @str = Rtrim(Ltrim(replace(replace(replace(replace(@SearchString,CHAR(147),CHAR(34)),CHAR(148),CHAR(34)),CHAR(91),CHAR(40)),CHAR(93),CHAR(41))))
         --END	
         --ELSE
         --BEGIN
         --	If Left(Ltrim(@SearchString),1) = '"' and Right(Rtrim(@SearchString),1) <> '"'
         --	BEGIN	
         --		SET  @str = Rtrim(Ltrim(replace(replace(replace(replace(@SearchString,char(147),char(34)),char(148),char(34)),CHAR(91),char(40)),CHAR(93),CHAR(41)))) +'"'
         --	END
         --	ELSE if Left(Ltrim(@SearchString),1) <> '"' and Right(Rtrim(@SearchString),1) = '"'
         --	Begin	
         --		SET  @str = '"'+  Rtrim(Ltrim(replace(replace(replace(replace(@SearchString,char(147),char(34)),char(148),char(34)),CHAR(91),char(40)),CHAR(93),CHAR(41))))
         --	END
         --	ELSE IF Left(Ltrim(@SearchString),1) <> '"' and Right(Rtrim(@SearchString),1) <> '"'
         --	Begin	
         --		SET  @str = '"'+ Rtrim(Ltrim(replace(replace(replace(replace(@SearchString,char(147),char(34)),char(148),char(34)),CHAR(91),char(40)),CHAR(93),CHAR(41)))) +'"'
         --	END
         --	Else
         --	BEGIN
         --		SET  @str = Rtrim(Ltrim(replace(replace(replace(replace(@SearchString,char(147),char(34)),char(148),char(34)),CHAR(91),char(40)),CHAR(93),CHAR(41))))
         --	END
         --End

         RETURN @SearchString;
     END;

GO

