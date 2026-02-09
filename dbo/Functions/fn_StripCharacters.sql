CREATE FUNCTION [dbo].[fn_StripCharacters](@Temp VarChar(20))
    Returns VarChar(20)
    AS
    Begin
		declare @pos int, @rtn varchar(20)
		set @pos = charIndex('.', @Temp)

        While PatIndex('%[^0-9]%', @Temp) > 0
		Begin
			Set @Temp = Stuff(@Temp, PatIndex('%[^0-9]%', @Temp), 1, '')
		END

		if @pos > 0
		BEgin
			set @rtn = SUBSTRING(@Temp, 0,@pos) + '.' + SUBSTRING(@Temp,@pos,2) 
		END
		else
		Begin
			set @rtn = @temp
		End

		Return @rtn
    End

GO

